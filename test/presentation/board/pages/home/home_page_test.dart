import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/application/di/injection.dart';
import 'package:prayer_times_tv/application/times/use_cases/load_times_use_case.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/announcement/rules/announcement_rules.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/board/rules/board_clock_rules.dart';
import 'package:prayer_times_tv/domain/board/rules/night_rest_rules.dart';
import 'package:prayer_times_tv/domain/device/enums/device_action_enum.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_location_read_model.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_colors_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_font_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_margin_enum.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slide_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slideshow_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/slideshow_rules.dart';
import 'package:prayer_times_tv/domain/weather/interfaces/weather_repository_interface.dart';
import 'package:prayer_times_tv/infrastructure/network/open_meteo_client.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/quran/quran_title_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/use_board_language.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/body/home_body.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/day_column.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/fajr_badge.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_grid.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/weather/weather_day_tile.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/reading_footer.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/frame/board_frame.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/frame/night_rest_view.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/choice_picker.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/menu_panel.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_menu_sheet.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_tab_bar.dart';
import 'package:prayer_times_tv/presentation/prayer_times_app.dart';
import 'package:prayer_times_tv/presentation/remote/pages/tvs/tvs_page.dart';
import 'package:quran_sync/quran_sync.dart';

import '../../../../helpers/fake_forecast.dart';

/// The board page on the TV's 1280×720 canvas: every design in every colour
/// theme, language and font lays out without overflow; the menus fit; the
/// remote, the mouse and the modes work; a reading can start at an ayah.
/// Text is measured with the real fonts, like on the TV. The audio plugin
/// and the TV's channel are faked (no sound in tests: the reader goes on at
/// reading pace). Each board is built on an empty screen: a board being
/// closed stops the shared Quran player.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const BoardSettingsReadModel defaults = BoardSettingsReadModel.defaults;
  // The parts of longer rows that a test looks for.
  String sleepTimer() =>
      strings.tvSleepTimer(10).split(CharConstants.middotSpaced).first;
  String rangeRepeat() =>
      strings.quranRepeat(strings.repeatRange(1, 1)).split(' (').first;

  Future<void> loadFont(String family, List<String> files) async {
    final FontLoader loader = FontLoader(family);
    for (final String f in files) {
      loader.addFont(File(f).readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }

  // False = a Google Play copy: Play updates it, the menu offers no update check.
  late bool selfUpdate;
  // The weather's source, never the real one in a test.
  final FakeForecast forecast = FakeForecast();
  // False = a phone or tablet: an ordinary mobile app without the TV rows.
  late bool tv;
  // How often the board asked the phone for its position (answer: denied).
  int locationCalls = 0;
  // The device has a location service (asks once at start, offers the row).
  bool canLocate = false;
  // A TV's pairing link waiting on the platform side (its QR opened the app).
  String? link;
  // The night-rest calls the board made ('rest' with ms to the wake, 'awake').
  final List<MethodCall> nightCalls = <MethodCall>[];
  // The rest's "may switch the screen off" requests ('allowScreenOff',
  // 'releaseScreenOff'): a rest asks for the power, no rest gives it back.
  final List<String> screenOffCalls = <String>[];

  setUpAll(() async {
    final TestDefaultBinaryMessenger messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.ryanheise.just_audio.methods'),
      (MethodCall call) async => <String, Object?>{},
    );
    bool keepScreenOn = true;
    selfUpdate = true;
    tv = true;
    messenger.setMockMethodCallHandler(
      const MethodChannel('prayer_tv/platform'),
      (MethodCall call) async {
        if (call.method == 'location') {
          locationCalls++;
          return <String, Object?>{'result': 'denied'};
        }
        if (call.method == 'takeLink') {
          final String? taken = link;
          link = null;
          return taken;
        }
        if (call.method == 'rest' || call.method == 'awake') {
          nightCalls.add(call);
        }
        if (call.method == 'allowScreenOff' ||
            call.method == 'releaseScreenOff') {
          screenOffCalls.add(call.method);
        }
        if (call.method == 'setKeepScreenOn') {
          keepScreenOn = call.arguments == true;
        }
        return call.method == 'status'
            ? <String, Object?>{
                'autoStart': true,
                'canOpen': false,
                'homeMode': false,
                'keepScreenOn': keepScreenOn,
                'tvSleepMs': 10 * Duration.millisecondsPerMinute,
                'selfUpdate': selfUpdate,
                'tv': tv,
                'canLocate': canLocate,
              }
            : null;
      },
    );
    const String fonts =
        'web/fonts'; // the repo's own copy (CI has no Flutter font cache)
    await loadFont('Roboto', <String>[
      for (final String w in <String>[
        'Thin',
        'Light',
        'Regular',
        'Medium',
        'Bold',
      ])
        '$fonts/Roboto-$w.ttf',
    ]);
    await loadFont('packages/quran_sync/AmiriQuran', <String>[
      '../quran_sync/assets/fonts/AmiriQuran-Regular.ttf',
    ]);
    for (final BoardFontEnum f in <BoardFontEnum>[
      BoardFontEnum.serif,
      BoardFontEnum.rounded,
    ]) {
      await loadFont(f.family, <String>['assets/fonts/${f.family}.ttf']);
    }
    await configureDependencies();
    getIt
      ..unregister<OpenMeteoClient>()
      ..registerSingleton<OpenMeteoClient>(forecast);
    await getIt<LoadTimesUseCase>()(instant: DateTime.utc(2026, 11, 27, 7));
  });

  SettingsRepositoryInterface settings() =>
      getIt<SettingsRepositoryInterface>();

  // Tests have no audio backend: the board must work on without sound, and
  // the package logs that once per reading. Only that expected line is
  // silenced, for the length of one test; every other message still prints.
  void quietAudio() {
    final DebugPrintCallback print = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message?.startsWith('quran_sync: audio failed') ?? false) return;
      print(message, wrapWidth: wrapWidth);
    };
    addTearDown(() => debugPrint = print);
  }

  Future<void> pumpBoard(WidgetTester tester, BoardSettingsReadModel s) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    settings().write(s);
    useBoardLanguage(s.language);
    await tester.pumpWidget(
      PrayerTimesApp(key: ValueKey<Object>(s), language: s.language),
    );
    for (int i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  testWidgets('every design × theme × language × font renders, menus fit', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final QuranSessionInterface quran = getIt<QuranSessionInterface>();
    expect(quran.available, isTrue);

    for (final BoardColorsEnum colors in BoardColorsEnum.values) {
      for (final ScreenDesignEnum design in ScreenDesignEnum.values) {
        await pumpBoard(
          tester,
          defaults.withDesign(design).copyWith(colors: colors),
        );
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull, reason: '$design / $colors');
      }
    }
    for (final ScreenDesignEnum design in ScreenDesignEnum.values) {
      await pumpBoard(
        tester,
        defaults.withDesign(design).copyWith(language: BoardLanguageEnum.en),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull, reason: '$design / English');
    }
    await tester.runAsync(quran.stop);
    for (final BoardFontEnum font in <BoardFontEnum>[
      BoardFontEnum.serif,
      BoardFontEnum.rounded,
    ]) {
      for (final ScreenDesignEnum design in ScreenDesignEnum.values) {
        await pumpBoard(
          tester,
          defaults
              .withDesign(design)
              .copyWith(font: font, margin: ScreenMarginEnum.large),
        );
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull, reason: '$design / $font');
      }
    }

    await pumpBoard(tester, defaults);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.text(strings.close), findsOneWidget);
    expect(
      tester.getRect(find.text(strings.close)).bottom,
      lessThan(712),
      reason: 'menu must fit on the 720-px canvas',
    );
    expect(find.text(strings.checkAppUpdate), findsOneWidget);
    expect(find.text(strings.tvSettings), findsOneWidget);
    expect(find.text(strings.useMyLocation), findsNothing);
    expect(
      locationCalls,
      0,
      reason: 'a TV without a location service never asks for its location',
    );
    expect(find.text(strings.keepScreenOn(strings.on)), findsOneWidget);
    expect(
      find.textContaining(sleepTimer()),
      findsOneWidget,
      reason: "the TV's own timer is shown while the screen is kept on",
    );
    screenOffCalls.clear();
    await click(tester, find.text(strings.keepScreenOn(strings.on)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text(strings.keepScreenOn(strings.screenNightRest)),
      findsOneWidget,
      reason: 'on → on with a night rest',
    );
    expect(settings().read().nightRest, isTrue);
    expect(screenOffCalls, <String>[
      'allowScreenOff',
    ], reason: 'a rest asks Android to let it switch the screen off');
    await click(
      tester,
      find.text(strings.keepScreenOn(strings.screenNightRest)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(settings().read().morningRest, isTrue, reason: 'night + morning');
    expect(settings().read().nightRest, isTrue);
    await click(
      tester,
      find.text(strings.keepScreenOn(strings.screenBothRest)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(settings().read().nightRest, isFalse, reason: 'morning only');
    expect(settings().read().morningRest, isTrue);
    await click(
      tester,
      find.text(strings.keepScreenOn(strings.screenMorningRest)),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(strings.keepScreenOn(strings.off)), findsOneWidget);
    expect(settings().read().nightRest, isFalse, reason: 'off ends the rest');
    expect(settings().read().morningRest, isFalse);
    expect(
      screenOffCalls.last,
      'releaseScreenOff',
      reason: 'no rest gives the screen-off power back',
    );
    expect(find.textContaining(sleepTimer()), findsNothing);
    await click(tester, find.text(strings.keepScreenOn(strings.off)));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(strings.keepScreenOn(strings.on)), findsOneWidget);
    final BuildContext? focused = FocusManager.instance.primaryFocus?.context;
    expect(
      find.descendant(
        of: find.byElementPredicate((Element e) => e == focused),
        matching: find.textContaining("Kur'an moduna"),
      ),
      findsOneWidget,
      reason: 'the menu opens with its first row focused',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(seconds: 1));

    tv = false;
    canLocate = true;
    await pumpBoard(tester, defaults);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    // Owner 2026-12-19: TV features never show on a phone (a paired phone
    // reaches them only in its remote screen), phone features never on a TV.
    for (final String row in <String>[
      strings.tvSettings,
      strings.autoStart(CharConstants.empty).trim(),
      strings.homeMode(CharConstants.empty).trim(),
      strings.screenMargin(CharConstants.empty).trim(),
      strings.otherApps,
      strings.dateSettings,
      strings.announcementMenu,
      strings.phonesMenu,
      strings.slideshowMenu(CharConstants.empty).trim(),
      strings.screenNightRest,
      strings.screenBothRest,
      strings.screenMorningRest,
      strings.nightRest(CharConstants.empty).trim(),
      strings.morningRest(CharConstants.empty).trim(),
    ]) {
      expect(
        find.textContaining(row),
        findsNothing,
        reason: 'a phone is an ordinary mobile app: no "$row"',
      );
    }
    expect(
      find.textContaining(strings.keepScreenOn(CharConstants.empty).trim()),
      findsOneWidget,
    );
    expect(
      locationCalls,
      1,
      reason: 'a device with location asks once by itself at start',
    );
    await click(tester, find.text(strings.useMyLocation));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(locationCalls, 2);
    expect(find.textContaining(strings.locationDenied), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(seconds: 1));
    tv = true;
    canLocate = false;

    selfUpdate = false;
    await pumpBoard(tester, defaults);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text(strings.checkAppUpdate),
      findsNothing,
      reason: 'a Google Play copy is updated by Play only',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(seconds: 1));
    selfUpdate = true;

    await pumpBoard(tester, defaults.withDesign(ScreenDesignEnum.quranSide));
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.text("Kur'an"), findsOneWidget);
    expect(
      find.textContaining(strings.quranReading(CharConstants.empty).trim()),
      findsOneWidget,
    );
    expect(find.text(strings.quranVoices), findsOneWidget);
    expect(
      find.textContaining(strings.colorTheme(CharConstants.empty).trim()),
      findsNothing,
    );
    expect(tester.getRect(find.text(strings.close)).bottom, lessThan(712));
    // Listening as in the Quran app: each row one step on OK (2026-12-18).
    expect(find.text(strings.quranVolume(100)), findsOneWidget);
    await click(tester, find.text(strings.quranSpeed(strings.speedNormal)));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(strings.quranSpeed(strings.speedBrisk)), findsOneWidget);
    expect(quran.player.speed.value, 1.25);
    expect(
      find.text(strings.quranRepeatTimes(strings.repeatEndless)),
      findsOneWidget,
    );
    for (final String mode in <String>[
      strings.repeatAll,
      strings.repeatOff,
      strings.repeatAyah,
    ]) {
      await click(tester, find.text(strings.quranRepeat(mode)));
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.textContaining(rangeRepeat()), findsOneWidget);
    expect(
      find.textContaining(
        strings.quranRangeEnd(1).split(CharConstants.colon).first,
      ),
      findsOneWidget,
    );
    expect(find.text(strings.quranRangeHere), findsOneWidget);
    expect(
      find.textContaining(strings.quranRepeatGap(CharConstants.empty).trim()),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull, reason: 'the longest Kur\'an menu');
    expect(tester.getRect(find.text(strings.close)).bottom, lessThan(712));
    await click(tester, find.textContaining(rangeRepeat()));
    await tester.pump(const Duration(seconds: 1));
    expect(quran.player.repeat.value?.mode, QuranRepeatMode.all);
    await click(tester, find.text(strings.openSettings));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(strings.settings), findsOneWidget);
    expect(
      find.textContaining(strings.colorTheme(CharConstants.empty).trim()),
      findsOneWidget,
    );
    expect(
      find.textContaining(strings.quranReading(CharConstants.empty).trim()),
      findsNothing,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(seconds: 1));
    final TestGesture mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    await mouse.addPointer(location: const Offset(640, 300));
    await mouse.moveTo(const Offset(650, 310));
    await tester.pump();
    expect(
      find.byIcon(Icons.play_arrow),
      findsOneWidget,
      reason: 'control bar on pointer move; the Quran opens paused',
    );
    final Offset play = tester.getCenter(find.byIcon(Icons.play_arrow));
    await mouse.moveTo(play);
    await mouse.down(play);
    await mouse.up();
    await tester.pump();
    expect(quran.player.userPaused.value, isFalse);
    expect(find.byIcon(Icons.pause), findsOneWidget);
    await mouse.removePointer();
    await tester.runAsync(quran.stop);

    await pumpBoard(tester, defaults.withDesign(ScreenDesignEnum.balanced));
    for (final LogicalKeyboardKey key in <LogicalKeyboardKey>[
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.channelUp,
      LogicalKeyboardKey.channelDown,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump(const Duration(seconds: 1));
    }
    expect(
      settings().read().design,
      ScreenDesignEnum.balanced,
      reason: 'no key changes the mode: only the menu does',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(seconds: 1));
    expect(
      settings().read().design,
      ScreenDesignEnum.verse,
      reason: '▸ steps to the next times design',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump(const Duration(seconds: 1));
    expect(settings().read().design, ScreenDesignEnum.balanced);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    expect(
      settings().read().design.isQuran,
      isTrue,
      reason: "the settings' first row goes to the Quran mode",
    );
    expect(quran.player.isActive, isTrue);
    expect(
      quran.player.userPaused.value,
      isTrue,
      reason: 'opening the Quran screen does not start the sound',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump(const Duration(seconds: 1));
    expect(quran.player.userPaused.value, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(seconds: 1));
    expect(settings().read().design.isQuran, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    expect(settings().read().design, ScreenDesignEnum.balanced);
    expect(quran.player.isActive, isFalse);

    await pumpBoard(tester, defaults.withDesign(ScreenDesignEnum.quranSide));
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    await click(
      tester,
      find.textContaining(strings.quranReading(CharConstants.empty).trim()),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(find.text('2. Bakara'));
    await tester.pump();
    await click(tester, find.text('2. Bakara'));
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.textContaining(strings.quranChooseAyah(CharConstants.empty).trim()),
      findsOneWidget,
    );
    final Finder five = find.descendant(
      of: find.byType(ChoicePicker),
      matching: find.text('5'),
    );
    await tester.ensureVisible(five);
    await tester.pump();
    await click(tester, five);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(quranTitleCopy(quran.readingTitle), contains('Bakara 5'));
    expect(quran.player.position.value?.surah, 2);
    expect(quran.player.position.value?.ayah, 5);
    expect(find.byType(ChoicePicker), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(seconds: 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.channelDown);
    await tester.pump(const Duration(seconds: 1));
    expect(settings().read().design.isQuran, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    final BoardSettingsReadModel kept = settings().read();
    expect(kept.design.isQuran, isFalse);
    expect(
      (kept.quranSurah, kept.quranAyah),
      (2, 5),
      reason: 'switching mode keeps the reading chosen in the Quran menu',
    );
    await tester.runAsync(quran.stop);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'a finger on a device that calls itself a TV gives the phone layout',
    (WidgetTester tester) async {
      quietAudio();
      tester.view.physicalSize = const Size(860, 1864);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await pumpBoard(tester, defaults);
      expect(
        find.byTooltip(strings.settings),
        findsNothing,
        reason: 'TV board first',
      );
      await tester.tapAt(const Offset(215, 466));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(
        find.byTooltip(strings.settings),
        findsOneWidget,
        reason: 'phone top bar',
      );
      await tester.runAsync(getIt<QuranSessionInterface>().stop);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a TV announcement: fits the board, ◂ ▸ reach it, menu opens it',
    (WidgetTester tester) async {
      quietAudio();
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final String longest = AnnouncementRules.clean(
        List<String>.generate(
          AnnouncementRules.maxLines,
          (int i) =>
              'Cuma namazından sonra kermes var, herkes davetlidir $i '
              've yardımlar toplanacaktır.',
        ).join('\n'),
      );
      for (final String text in <String>['Kermes', longest, 'A' * 400]) {
        await pumpBoard(tester, defaults.withAnnouncement(text));
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull, reason: text);
        expect(find.text(AnnouncementRules.clean(text)), findsOneWidget);
      }

      await pumpBoard(tester, defaults.withDesign(ScreenDesignEnum.simple));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(seconds: 1));
      expect(
        settings().read().design,
        ScreenDesignEnum.classic,
        reason: 'no announcement: ◂ ▸ skip its screen',
      );
      await pumpBoard(
        tester,
        defaults.withAnnouncement('Kermes').withDesign(ScreenDesignEnum.simple),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(seconds: 1));
      expect(settings().read().design, ScreenDesignEnum.announcement);

      await pumpBoard(tester, defaults);
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester.getRect(find.text(strings.close)).bottom,
        lessThan(712),
        reason: 'the menu with the announcement and phone rows still fits',
      );
      expect(
        find.text(strings.phonesMenu),
        findsOneWidget,
        reason: 'TV pairs phones',
      );
      expect(find.text(strings.tvsMenu), findsNothing, reason: 'a phone row');
      await click(tester, find.text(strings.announcementMenu));
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(find.byType(TextField), 'Hatim duası cuma');
      await tester.tap(find.text(strings.announcementSave));
      for (int i = 0; i < 3; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(tester.takeException(), isNull);
      expect(find.text('Hatim duası cuma'), findsOneWidget);
      expect(settings().read().design, ScreenDesignEnum.announcement);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(seconds: 1));
      expect(
        settings().read().design,
        ScreenDesignEnum.classic,
        reason: 'the remote works on the board again after the editor',
      );

      tv = false;
      await pumpBoard(tester, defaults);
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.textContaining(strings.announcementMenu),
        findsNothing,
        reason: 'the announcement is for TVs only',
      );
      tv = true;
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('every app lifecycle change reads the device clock again', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpBoard(tester, defaults);
    final HomeCubit cubit = tester
        .element(find.byType(HomeBody))
        .read<HomeCubit>();
    String hhmm(DateTime t) =>
        '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
    for (final AppLifecycleState s in <AppLifecycleState>[
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      // One minute behind, same prayer period: the board model is equal,
      // only the shown "HH:MM" differs (the 2026-12-12 mosque TV bug).
      final DateTime stale = BoardClockRules.turkey(DateTime.now())
          .subtract(const Duration(minutes: 1));
      cubit.clock.value = stale;
      tester.element(find.byType(HomeBody)).markNeedsBuild();
      await tester.pump();
      expect(find.text(hhmm(stale)), findsWidgets, reason: 'stale shown');
      tester.binding.handleAppLifecycleStateChanged(s);
      await tester.pump();
      final DateTime now = BoardClockRules.turkey(DateTime.now());
      expect(
        now.difference(cubit.clock.value).inSeconds.abs(),
        lessThan(2),
        reason: 'the clock reads the device again after $s',
      );
      expect(
        find.text(hhmm(now)),
        findsWidgets,
        reason: 'the board shows the real HH:MM after $s',
      );
    }
    await tester.runAsync(getIt<QuranSessionInterface>().stop);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a pairing link that opened the app shows the TV list', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpBoard(tester, defaults);
    expect(find.byType(TvsPage), findsNothing);
    link = 'prayertimes://pair/v1.tv.key.pair';
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TvsPage), findsOneWidget);
    expect(link, isNull, reason: 'the link is taken once');
    await tester.runAsync(getIt<QuranSessionInterface>().stop);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a TV rests at night; a key brings it back and puts it off', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    nightCalls.clear();
    await pumpBoard(tester, defaults.copyWith(nightRest: true));
    final HomeCubit cubit = tester
        .element(find.byType(HomeBody))
        .read<HomeCubit>();
    final DateTime now = cubit.now;
    final DateTime day = DateTime(now.year, now.month, now.day);
    final List<int> times = cubit.state.board.schedule.minutes;
    final DateTime night = day.add(Duration(minutes: times.first - 120));
    cubit.night.check(night);
    await tester.pump();
    expect(find.byType(NightRestView), findsOneWidget, reason: 'dark at night');
    expect(find.byType(BoardFrame), findsNothing, reason: 'nothing drawn');
    expect(nightCalls.single.method, 'rest');
    expect(
      nightCalls.single.arguments,
      const Duration(minutes: 90).inMilliseconds,
      reason: 'wakes 30 minutes before imsak',
    );
    final HomeState dark = cubit.state;
    cubit.onSecond(night, night.add(const Duration(minutes: 1)));
    await tester.pump();
    expect(
      identical(cubit.state, dark),
      isTrue,
      reason: 'while resting the minute rebuilds nothing',
    );
    cubit.clock.value = night;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(find.byType(NightRestView), findsNothing, reason: 'a key wakes it');
    expect(nightCalls.last.method, 'awake');
    expect(
      cubit.state,
      isNot(isA<HomeMenuState>()),
      reason: 'the key only woke it',
    );
    cubit.night.check(night.add(const Duration(minutes: 9)));
    await tester.pump();
    expect(
      find.byType(NightRestView),
      findsNothing,
      reason: 'a key puts the rest off while the remote is in use',
    );
    cubit.night.check(night.add(NightRestRules.idle));
    await tester.pump();
    expect(
      find.byType(NightRestView),
      findsOneWidget,
      reason: 'left alone for the idle time, it rests again',
    );
    cubit.night.check(day.add(Duration(minutes: times.first)));
    await tester.pump();
    expect(find.byType(NightRestView), findsNothing, reason: 'morning');
    settings().write(defaults);
    cubit.night.check(night.add(const Duration(days: 1)));
    await tester.pump();
    expect(find.byType(NightRestView), findsNothing, reason: 'setting off');
    await tester.runAsync(getIt<QuranSessionInterface>().stop);
    await tester.pumpWidget(const SizedBox());
  });

  // 2026-12-23: an Android 16 TV sends Back as a key and as "go back", Android
  // 17 only as "go back" (measured): one press closed the whole picker, and a
  // resting TV would have stayed dark.
  // 2026-12-30: on Android 14 the "go back" came after the key was up again, so
  // it counted as a second press: two lists back at once.
  for (final int android in <int>[14, 16, 17]) {
    testWidgets('Back on an Android $android TV: one step in the '
        'picker, ends a rest', (WidgetTester tester) async {
      quietAudio();
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpBoard(tester, defaults.copyWith(nightRest: true));
      final HomeCubit cubit = tester
          .element(find.byType(HomeBody))
          .read<HomeCubit>();
      cubit.ticker.stop();
      Future<void> settle() async {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(seconds: 1));
      }

      Future<void> back() async {
        const LogicalKeyboardKey key = LogicalKeyboardKey.goBack;
        const PhysicalKeyboardKey at = PhysicalKeyboardKey.escape;
        if (android < 17) await tester.sendKeyDownEvent(key, physicalKey: at);
        if (android == 14) await tester.sendKeyUpEvent(key, physicalKey: at);
        await tester.binding.handlePopRoute();
        if (android == 16) await tester.sendKeyUpEvent(key, physicalKey: at);
        await settle();
      }

      cubit.showMenu(BoardMenuEnum.place);
      await settle();
      await settle();
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await settle();
      await settle();
      expect(find.text('Pendik'), findsOneWidget, reason: 'the districts');
      await back();
      expect(find.text('Pendik'), findsNothing);
      expect(find.text('İstanbul'), findsOneWidget, reason: 'the provinces');
      await back();
      expect((cubit.state as HomeMenuState).menu, BoardMenuEnum.settings);
      await back();
      expect(cubit.state, isNot(isA<HomeMenuState>()));

      final DateTime now = cubit.now;
      final DateTime night = DateTime(
        now.year,
        now.month,
        now.day,
      ).add(Duration(minutes: cubit.state.board.schedule.minutes.first - 120));
      cubit.clock.value = night;
      cubit.night.check(night.add(NightRestRules.idle));
      expect(cubit.night.isResting, isTrue);
      await back();
      expect(cubit.night.isResting, isFalse, reason: 'Back is a key too');
      await tester.runAsync(getIt<QuranSessionInterface>().stop);
      await tester.pumpWidget(const SizedBox());
    });
  }

  // 2026-12-23: the board compared with the clock from before the TV slept, took
  // the remote as left alone for hours and switched the TV off again at once.
  testWidgets('a TV switched on by hand at night stays on', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpBoard(tester, defaults.copyWith(nightRest: true));
    final HomeCubit cubit = tester
        .element(find.byType(HomeBody))
        .read<HomeCubit>();
    final DateTime now = cubit.ticker.read();
    cubit.background();
    cubit.clock.value = now.subtract(const Duration(hours: 3));
    cubit.foreground();
    expect(
      cubit.night.usedAt!.difference(now).inMinutes,
      0,
      reason: 'switched on now, not when the board last ran',
    );
    await tester.runAsync(getIt<QuranSessionInterface>().stop);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a key on another page puts the rest off too; a rest leaves it', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpBoard(tester, defaults.copyWith(nightRest: true));
    final BuildContext board = tester.element(find.byType(HomeBody));
    final HomeCubit cubit = board.read<HomeCubit>();
    // The board's own second would bring the real time of day back and, by
    // day, end the rest this test began (it passed only at night, 2026-12-23).
    cubit.ticker.stop();
    final DateTime now = cubit.now;
    final DateTime night = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(Duration(minutes: cubit.state.board.schedule.minutes.first - 120));
    unawaited(
      Navigator.of(board).push(
        MaterialPageRoute<void>(
          builder: (_) => const Material(child: Text('another page')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    cubit.clock.value = night;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    cubit.night.check(night.add(const Duration(minutes: 5)));
    expect(cubit.night.isResting, isFalse, reason: 'the remote is in use');
    cubit.night.check(night.add(const Duration(minutes: 11)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(NightRestView), findsOneWidget);
    expect(find.text('another page'), findsNothing);
    cubit.night.used();
    await tester.runAsync(getIt<QuranSessionInterface>().stop);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the web board rests too: its menu row, the wake lock let go', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final DeviceInterface native = getIt<DeviceInterface>();
    final _WebDevice web = _WebDevice(native);
    getIt.allowReassignment = true;
    getIt.registerSingleton<DeviceInterface>(web);
    addTearDown(() => getIt.registerSingleton<DeviceInterface>(native));
    await pumpBoard(tester, defaults);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    final Finder on = find.text(strings.keepScreenOn(strings.on));
    expect(on, findsOneWidget, reason: 'the rest row on the web');
    expect(tester.takeException(), isNull, reason: 'the menu scrolls to it');
    for (final String next in <String>[
      strings.screenNightRest,
      strings.screenBothRest,
      strings.screenMorningRest,
      strings.on,
    ]) {
      final Finder row = find.textContaining(strings.keepScreenOn('').trim());
      await tester.ensureVisible(row);
      await tester.pump(const Duration(milliseconds: 400));
      await click(tester, row);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(strings.keepScreenOn(next)), findsOneWidget);
    }
    expect(
      settings().read().nightRest || settings().read().morningRest,
      isFalse,
      reason: 'no "off" on the web: the browser holds the screen',
    );
    await click(tester, find.text(strings.keepScreenOn(strings.on)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(settings().read().nightRest, isTrue);
    await pumpBoard(tester, defaults.copyWith(nightRest: true));
    final HomeCubit cubit = tester
        .element(find.byType(HomeBody))
        .read<HomeCubit>();
    final DateTime now = cubit.now;
    final DateTime night = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(Duration(minutes: cubit.state.board.schedule.minutes.first - 120));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    cubit.night.check(night);
    expect(cubit.night.isResting, isTrue);
    expect(web.calls, <String>['rest'], reason: 'the wake lock let go');
    cubit.night.used();
    expect(web.calls, <String>['rest', 'awake']);
    await tester.runAsync(getIt<QuranSessionInterface>().stop);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a phone chooses what the TV reads; a bad choice is left alone', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpBoard(tester, defaults);
    final HomeCubit cubit = tester
        .element(find.byType(HomeBody))
        .read<HomeCubit>();
    await tester.runAsync(
      () => cubit.look.applyRemote(<String, Object?>{
        'quranPassage': -1,
        'quranSurah': 36,
        'quranAyah': 1,
      }),
    );
    await tester.pump();
    BoardSettingsReadModel s = settings().read();
    expect((s.wholeQuran, s.quranSurah, s.quranAyah), (true, 36, 1));
    expect(s.design.isQuran, isFalse, reason: 'chosen, not started');
    await tester.runAsync(
      () => cubit.look.applyRemote(<String, Object?>{
        'quranPassage': -1,
        'quranSurah': 200,
        'quranAyah': 1,
      }),
    );
    await tester.pump();
    s = settings().read();
    expect(s.quranSurah, 36, reason: 'no surah 200: never saved');
    await tester.runAsync(getIt<QuranSessionInterface>().stop);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a phone\'s new announcement comes to the front at once, '
      'also from a night rest', (WidgetTester tester) async {
    quietAudio();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpBoard(tester, defaults.copyWith(nightRest: true));
    final HomeCubit cubit = tester
        .element(find.byType(HomeBody))
        .read<HomeCubit>();
    final DateTime now = cubit.now;
    final DateTime night = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(Duration(minutes: cubit.state.board.schedule.minutes.first - 120));
    cubit.night.check(night);
    expect(cubit.night.isResting, isTrue, reason: 'resting before');
    const Key page = Key('a page over the board');
    unawaited(
      Navigator.of(tester.element(find.byType(HomeBody))).push<void>(
        MaterialPageRoute<void>(builder: (_) => const SizedBox(key: page)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(page), findsOneWidget);
    cubit.look.switchMode();
    expect(cubit.state.board.settings.design.isQuran, isTrue);
    // The phone's copy is old: it sends the new text alone.
    final Map<String, Object?> patch = <String, Object?>{
      'announcement': 'Kermes',
    };
    await tester.runAsync(() => cubit.look.applyRemote(patch));
    await tester.pumpAndSettle();
    expect(find.byKey(page), findsNothing, reason: 'the page gave way');
    expect(cubit.night.isResting, isFalse);
    expect(cubit.state.board.settings.design, ScreenDesignEnum.announcement);
    await tester.runAsync(getIt<QuranSessionInterface>().stop);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the slideshow turns screens on a TV and never saves them', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpBoard(
      tester,
      defaults.copyWith(
        slideshow: const SlideshowReadModel(
          on: true,
          slides: <SlideReadModel>[
            SlideReadModel(ScreenDesignEnum.ayah, 5),
            SlideReadModel(ScreenDesignEnum.hadith, 10),
          ],
        ),
      ),
    );
    final HomeCubit cubit = tester
        .element(find.byType(HomeBody))
        .read<HomeCubit>();
    ScreenDesignEnum shown() => cubit.state.board.settings.design;
    final DateTime t0 = cubit.now;
    DateTime at(int s) => t0.add(Duration(seconds: s));
    cubit.onSecond(t0, at(1));
    expect(shown(), ScreenDesignEnum.ayah);
    cubit.onSecond(at(1), at(6));
    expect(shown(), ScreenDesignEnum.hadith, reason: 'the verse had 5 s');
    cubit.onSecond(at(6), at(16));
    expect(shown(), ScreenDesignEnum.ayah, reason: 'round and round');
    expect(
      settings().read().design,
      defaults.design,
      reason: 'a slide is shown, never written to settings.json',
    );
    cubit.clock.value = at(16);
    cubit.look.switchDesign(1);
    expect(
      shown(),
      ScreenDesignEnum.hadith,
      reason: '▸ goes to the next slide',
    );
    expect(settings().read().design, defaults.design);
    settings().write(settings().read().withAnnouncement('Kermes'));
    cubit.onSecond(at(16), at(17));
    expect(
      shown(),
      ScreenDesignEnum.announcement,
      reason: 'a new announcement shows at once, the show keeps going',
    );
    cubit.onSecond(at(17), at(17 + SlideshowRules.defaultSeconds));
    expect(shown(), ScreenDesignEnum.ayah, reason: 'then the next round');
    settings().write(defaults);
    cubit.onSecond(at(17 + SlideshowRules.defaultSeconds), at(28));
    expect(shown(), defaults.design, reason: 'off: the chosen screen is back');
    await tester.runAsync(getIt<QuranSessionInterface>().stop);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the weather slide asks once an hour, shows and fits', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const SlideshowReadModel show = SlideshowReadModel(
      on: true,
      slides: <SlideReadModel>[
        SlideReadModel(ScreenDesignEnum.classic, 5),
        SlideReadModel(ScreenDesignEnum.weather, 10),
      ],
    );
    await pumpBoard(tester, defaults);
    expect(forecast.calls, 0, reason: 'no weather slide: nothing is asked');
    HomeCubit cubit() =>
        tester.element(find.byType(HomeBody)).read<HomeCubit>();
    for (final (BoardLanguageEnum language, BoardFontEnum font)
        in <(BoardLanguageEnum, BoardFontEnum)>[
          for (final BoardLanguageEnum l in BoardLanguageEnum.values)
            for (final BoardFontEnum f in BoardFontEnum.values) (l, f),
        ]) {
      await pumpBoard(
        tester,
        defaults.copyWith(slideshow: show, language: language, font: font),
      );
      final HomeCubit c = cubit();
      final DateTime t0 = c.now;
      await tester.runAsync(() => c.weather.maybeSync(t0));
      expect(c.state.board.weather, isNotNull);
      final DateTime t1 = t0.add(const Duration(seconds: 1));
      c.onSecond(t0, t1);
      c.onSecond(t1, t1.add(const Duration(seconds: 5)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull, reason: '$language / $font');
      expect(c.state.board.settings.design, ScreenDesignEnum.weather);
      expect(find.text('-12°'), findsOneWidget, reason: 'the weather now');
      expect(find.text(strings.weatherSource), findsOneWidget);
      expect(find.text(strings.weatherRain(100)), findsOneWidget);
      expect(find.byType(WeatherDayTile), findsNWidgets(5));
      expect(
        tester.getRect(find.text(strings.weatherSource)).bottom,
        lessThan(tester.getRect(find.byType(ReadingFooter)).top),
      );
      expect(
        tester.getRect(find.byType(WeatherDayTile).first).bottom,
        lessThanOrEqualTo(tester.getRect(find.text(strings.weatherSource)).top),
      );
    }
    expect(forecast.calls, 1, reason: 'one download serves the hour');
    final HomeCubit c = cubit();
    await tester.runAsync(
      () => c.weather.maybeSync(c.now.add(const Duration(hours: 1))),
    );
    expect(forecast.calls, 2);
    expect(
      getIt<WeatherRepositoryInterface>().read(c.state.board.place),
      isNotNull,
    );
    expect(settings().read().design, defaults.design);
    await tester.runAsync(getIt<QuranSessionInterface>().stop);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('on an upright phone screen every design and menu fits', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final QuranSessionInterface quran = getIt<QuranSessionInterface>();
    for (final ScreenDesignEnum design in ScreenDesignEnum.values) {
      for (final BoardLanguageEnum language in BoardLanguageEnum.values) {
        await pumpBoard(
          tester,
          defaults.withDesign(design).copyWith(language: language),
        );
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull, reason: '$design / $language');
      }
    }
    await tester.runAsync(quran.stop);

    await pumpBoard(tester, defaults);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text(strings.close)).bottom, lessThan(1272));
    expect(tester.getRect(find.text(strings.close)).right, lessThan(712));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(seconds: 1));

    await pumpBoard(tester, defaults.withDesign(ScreenDesignEnum.quranSide));
    final TestGesture finger = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    await finger.addPointer(location: const Offset(360, 600));
    await finger.moveTo(const Offset(370, 610));
    await tester.pump();
    expect(tester.takeException(), isNull, reason: 'control bar fits');
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    await finger.removePointer();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(
      find.textContaining(strings.quranReading(CharConstants.empty).trim()),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull, reason: 'reading picker fits');
    await tester.runAsync(quran.stop);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a touch phone: own upright designs, menus as a bottom sheet', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tv = false;
    addTearDown(() => tv = true);
    tester.view.physicalSize = const Size(860, 1864);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final QuranSessionInterface quran = getIt<QuranSessionInterface>();
    for (final ScreenDesignEnum design in ScreenDesignEnum.values) {
      await pumpBoard(tester, defaults.withDesign(design));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull, reason: '$design upright');
    }
    await tester.runAsync(quran.stop);
    await pumpBoard(tester, defaults.withDesign(ScreenDesignEnum.classic));
    expect(find.byType(PrayerGrid), findsOneWidget, reason: 'Klasik: tiles');
    await pumpBoard(tester, defaults.withDesign(ScreenDesignEnum.timeline));
    expect(find.byType(DayColumn), findsOneWidget, reason: 'upright day');

    await pumpBoard(tester, defaults);
    await tester.tap(find.byTooltip(strings.settings));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.byType(PhoneMenuSheet), findsOneWidget);
    expect(find.byType(MenuPanel), findsNothing, reason: 'TV panel only');
    expect(find.text(strings.close), findsNothing, reason: 'the ✕ closes');
    final Finder row = find.textContaining(
      strings.colorTheme(CharConstants.empty).trim(),
    );
    expect(
      tester
          .getSize(find.ancestor(of: row, matching: find.byType(TextButton)))
          .height,
      greaterThanOrEqualTo(48),
      reason: 'rows are finger-sized at the screen scale',
    );
    await tester.tap(find.textContaining(strings.location('Pendik')));
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull, reason: 'place picker fits');
    expect(find.text(strings.chooseProvince), findsOneWidget);
    await tester.tap(find.byTooltip(strings.back));
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.textContaining(strings.colorTheme(CharConstants.empty).trim()),
      findsOneWidget,
      reason: '← up',
    );

    await tester.tapAt(const Offset(215, 20));
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.byType(PhoneMenuSheet),
      findsNothing,
      reason: 'a tap outside the sheet closes it',
    );
    await tester.pumpWidget(const SizedBox());
  });

  // A user's photo (2026-12-16): the pill was cut off at the screen's left edge
  // and lay over the times.
  for (final Size phone in const <Size>[Size(360, 640), Size(412, 915)]) {
    testWidgets('the morning pill is whole and covers no time: $phone', (
      WidgetTester tester,
    ) async {
      quietAudio();
      tv = false;
      addTearDown(() => tv = true);
      tester.view.physicalSize = phone;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final RegExp nameOrTime = RegExp(
        r'^(İmsak|İMSAK|Güneş|GÜNEŞ|\d\d:\d\d)$',
      );
      final Finder inPill = find.descendant(
        of: find.byType(FajrBadge),
        matching: find.byType(Text),
      );
      for (final ScreenDesignEnum design in ScreenDesignEnum.values) {
        await pumpBoard(
          tester,
          defaults.withDesign(design).copyWith(font: BoardFontEnum.rounded),
        );
        expect(tester.takeException(), isNull, reason: '$design fits');
        final Rect pill = tester.getRect(find.byType(FajrBadge));
        expect(pill.left, greaterThanOrEqualTo(0), reason: '$design');
        expect(pill.right, lessThanOrEqualTo(phone.width), reason: '$design');
        final Set<Element> own = inPill.evaluate().toSet();
        for (final Element e in find.byType(Text).evaluate()) {
          final String words = (e.widget as Text).data ?? '';
          if (own.contains(e) || !nameOrTime.hasMatch(words)) continue;
          final Rect text = tester.getRect(
            find.byElementPredicate((Element x) => x == e),
          );
          expect(
            pill.overlaps(text.deflate(text.height / 5)),
            isFalse,
            reason: '$design: the pill over $words',
          );
        }
      }
      await tester.runAsync(getIt<QuranSessionInterface>().stop);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a sideways touch phone: full-screen board, floating buttons', (
    WidgetTester tester,
  ) async {
    quietAudio();
    tv = false;
    addTearDown(() => tv = true);
    tester.view.physicalSize = const Size(1864, 860);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final QuranSessionInterface quran = getIt<QuranSessionInterface>();
    for (final ScreenDesignEnum design in ScreenDesignEnum.values) {
      await pumpBoard(tester, defaults.withDesign(design));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull, reason: '$design sideways');
    }
    await tester.runAsync(quran.stop);
    await pumpBoard(tester, defaults);
    expect(find.byType(PhoneTabBar), findsNothing, reason: 'no bottom tabs');
    expect(
      find.byTooltip("Kur'an"),
      findsOneWidget,
      reason: 'the mode button floats with the settings',
    );
    expect(
      tester.getRect(find.byTooltip(strings.settings)).right,
      greaterThan(tester.view.physicalSize.width / 2 - 40),
      reason: 'the buttons float at the top right',
    );
    await tester.tap(find.byTooltip(strings.settings));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull, reason: 'sheet fits sideways');
    expect(find.byType(PhoneMenuSheet), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}

/// A mouse click, as on a TV with a mouse (a finger would switch the board
/// to the phone layout).
Future<void> click(WidgetTester tester, Finder finder) async {
  final Offset at = tester.getCenter(finder);
  final TestGesture g = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
  );
  await g.addPointer(location: at);
  await g.down(at);
  await g.up();
  await g.removePointer();
}

/// The board's device as the web version sees it: [isWeb], and the rest and
/// wake calls kept in [calls]; the rest is the test's own device.
final class _WebDevice implements DeviceInterface {
  _WebDevice(this._d);

  final DeviceInterface _d;
  final List<String> calls = <String>[];

  @override
  bool get isWeb => true;

  @override
  bool get usesPointer => _d.usesPointer;

  @override
  bool get fullScreen => false;

  @override
  Future<String?> filesDir() => _d.filesDir();

  @override
  Future<DeviceStatusReadModel> status() => _d.status();

  @override
  Future<bool> isOnline() => _d.isOnline();

  @override
  Future<void> run(DeviceActionEnum action) => _d.run(action);

  @override
  void sendTexts(Map<String, String> texts) {}

  @override
  Future<void> loadFonts() async {}

  @override
  Future<DeviceLocationReadModel> location() => _d.location();

  @override
  Future<String?> takeLink() => _d.takeLink();

  @override
  bool get canScan => false;

  @override
  Future<void> rest(Duration wakeIn) async => calls.add('rest');

  @override
  Future<void> awake() async => calls.add('awake');
}
