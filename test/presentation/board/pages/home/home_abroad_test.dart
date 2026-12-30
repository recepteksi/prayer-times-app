import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/application/di/injection.dart';
import 'package:prayer_times_tv/application/times/use_cases/load_times_use_case.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/interfaces/zones_interface.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/times/rules/prayer_calc_rules.dart';
import 'package:prayer_times_tv/domain/times/rules/times_rules.dart';
import 'package:prayer_times_tv/infrastructure/network/diyanet_client.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/use_board_language.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/body/home_body.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/place/place_picker.dart';
import 'package:prayer_times_tv/presentation/prayer_times_app.dart';

/// A year of the place's own calculated times, as Diyanet would publish them.
final class _Diyanet extends DiyanetClient {
  @override
  Future<List<Map<String, Object>>> fetchYearlyTable(PlaceEntity place) async {
    final PrayerCalcRules calc = PrayerCalcRules.istanbul.at(
      place.latitude!,
      place.longitude!,
    );
    final DateTime first = DateTime.now().toUtc();
    return <Map<String, Object>>[
      for (int i = -2; i < 363; i++)
        if (DateTime.utc(first.year, first.month, first.day + i)
            case final DateTime d)
          <String, Object>{
            'd': TimesRules.dayKey(d),
            'h': '1 Recep 1448',
            't': <String>[
              for (final int m in TimesRules.calculated(
                d,
                calc,
                (DateTime day) => getIt<ZonesInterface>().offset(
                  place.zone,
                  day.add(const Duration(hours: 12)),
                ),
              ))
                DateCopy.hhmm(m),
            ],
          },
    ];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const BoardSettingsReadModel defaults = BoardSettingsReadModel.defaults;
  final List<MethodCall> rests = <MethodCall>[];

  setUpAll(() async {
    final TestDefaultBinaryMessenger messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger
      ..setMockMethodCallHandler(
        const MethodChannel('com.ryanheise.just_audio.methods'),
        (MethodCall call) async => <String, Object?>{},
      )
      ..setMockMethodCallHandler(const MethodChannel('prayer_tv/platform'), (
        MethodCall call,
      ) async {
        if (call.method == 'rest') rests.add(call);
        return call.method == 'status' ? <String, Object?>{'tv': true} : null;
      });
    final FontLoader roboto = FontLoader('Roboto');
    for (final String w in <String>['Light', 'Regular', 'Medium', 'Bold']) {
      roboto.addFont(
        File('web/fonts/Roboto-$w.ttf')
            .readAsBytes()
            .then(ByteData.sublistView),
      );
    }
    await roboto.load();
    await configureDependencies();
    getIt
      ..unregister<DiyanetClient>()
      ..registerSingleton<DiyanetClient>(_Diyanet());
    await getIt<LoadTimesUseCase>()(instant: DateTime.now());
  });

  Future<void> settle(WidgetTester tester) async {
    for (
      int i = 0;
      i < 4 || i < 60 && find.text(strings.loadingList).evaluate().isNotEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<HomeCubit> board(WidgetTester tester, BoardSettingsReadModel s) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    getIt<SettingsRepositoryInterface>().write(s);
    useBoardLanguage(s.language);
    await tester.runAsync(
      () => getIt<LoadTimesUseCase>()(instant: DateTime.now()),
    );
    await tester.pumpWidget(PrayerTimesApp(language: s.language));
    await settle(tester);
    return tester.element(find.byType(HomeBody)).read<HomeCubit>();
  }

  testWidgets('the remote moves the board to New York, clock and all', (
    WidgetTester tester,
  ) async {
    final HomeCubit cubit = await board(tester, defaults);
    final DateTime turkey = cubit.now;
    cubit.night.used();
    cubit.showMenu(BoardMenuEnum.place);
    await settle(tester);
    expect(find.text('İstanbul'), findsWidgets, reason: 'as it always began');

    Future<void> choose(String label) async {
      final Finder cell = find.descendant(
        of: find.byType(PlacePicker),
        matching: find.text(label),
      );
      // As the remote does it: the arrows to the cell, then OK.
      final Finder focused = find.ancestor(
        of: cell,
        matching: find.byWidgetPredicate(
          (Widget w) => w is TextButton && (w.focusNode?.hasFocus ?? false),
        ),
      );
      for (final (LogicalKeyboardKey key, int most)
          in <(LogicalKeyboardKey, int)>[
            (LogicalKeyboardKey.arrowLeft, 90),
            (LogicalKeyboardKey.arrowRight, 90),
          ]) {
        for (int i = 0; i < most && focused.evaluate().isEmpty; i++) {
          await tester.sendKeyEvent(key);
          await tester.pump();
        }
      }
      expect(focused, findsOneWidget, reason: 'the arrows reach $label');
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await settle(tester);
      final Iterable<TextButton> lit = tester
          .widgetList<TextButton>(
            find.descendant(
              of: find.byType(PlacePicker),
              matching: find.byType(TextButton),
            ),
          )
          .where((TextButton b) => b.focusNode?.hasFocus ?? false);
      expect(
        tester
            .widgetList<Material>(
              find.descendant(
                of: find.byType(PlacePicker),
                matching: find.byType(Material),
              ),
            )
            .where((Material m) => m.color == AppPalette.accent)
            .length,
        lit.length,
        reason: 'only the chosen cell is lit',
      );
      expect(tester.takeException(), isNull);
    }

    await choose(strings.otherCountries);
    expect(find.text('Türkiye'), findsOneWidget, reason: 'the way back');
    await choose('A');
    expect(find.text('Almanya'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(find.text('Almanya'), findsNothing, reason: 'the letters again');
    await choose('A');
    await choose('Amerika Birleşik Devletleri');
    await choose('New York');
    expect(
      find.text(strings.chooseCity('New York')),
      findsOneWidget,
      reason: 'a short list asks for no letter',
    );
    await choose('New York');

    expect(cubit.state.board.place.label, 'New York / US');
    expect(getIt<SettingsRepositoryInterface>().read().place.abroad, isTrue);
    final int behind = turkey.difference(cubit.now).inMinutes;
    expect(behind, anyOf(closeTo(480, 1), closeTo(420, 1)));
    expect(cubit.state.board.today.date.day, cubit.now.day);
    expect(
      cubit.now.difference(cubit.night.usedAt!).inMinutes,
      lessThan(2),
      reason: 'the jump of the clock is no hour of leaving the TV alone',
    );
    expect(cubit.state.board.schedule.minutes[2], inInclusiveRange(700, 800));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a rest over the night the clocks change ends on time', (
    WidgetTester tester,
  ) async {
    const PlaceEntity berlin = PlaceEntity(
      diyanetId: 11002,
      district: 'Berlin',
      province: 'Berlin',
      country: 'DE',
      zone: 'Europe/Berlin',
      latitude: 52.524,
      longitude: 13.411,
    );
    final HomeCubit cubit = await board(
      tester,
      defaults.copyWith(place: berlin, nightRest: true),
    );
    final int imsak = cubit.state.board.schedule.minutes.first;
    int slept(DateTime from) {
      rests.clear();
      cubit.night
        ..used(at: from.subtract(const Duration(hours: 1)))
        ..check(from);
      final int ms = rests.single.arguments as int;
      cubit.night.used();
      return Duration(milliseconds: ms).inMinutes;
    }

    const int from = 30;
    final int usual = imsak - 30 - from;
    expect(slept(DateTime.utc(2027, 3, 27, 0, from)), usual);
    expect(slept(DateTime.utc(2027, 3, 28, 0, from)), usual - 60);
    expect(slept(DateTime.utc(2027, 10, 31, 0, from)), usual + 60);
    await tester.pumpWidget(const SizedBox());
  });
}
