import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/di/injection.dart';
import 'package:prayer_times_tv/application/remote/use_cases/answer_phone_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/listen_lan_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/open_pairing_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/publish_remote_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/read_remote_message_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/take_remote_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/tvs/link_tv_use_case.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_lan_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_inbox_read_model.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_colors_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_map_rules.dart';
import 'package:prayer_times_tv/infrastructure/remote/services/remote_cipher_service.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/board_colors_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/manage_tv_page.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/choice_sheet.dart';

import '../../../../application/remote/use_cases/remote_fakes.dart';

/// The phone's manage screen for a paired TV, on a 360×640 phone and a
/// 1280×720 window, against the site in memory and a TV made of its own use
/// cases: it shows what the TV reported; a colour picked from the list is
/// "sent" until the TV's minute applies it, then "done on the TV"; an
/// announcement written here reaches the TV; the Quran is started (the TV's
/// Quran screen) and stopped (back to its times screen); what it reads is
/// chosen here; nothing overflows.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final FakeSite site = FakeSite();
  final FakeStore phoneStore = FakeStore();
  final RemoteCipherService cipher = RemoteCipherService();
  late FakeStore tvStore;
  late Map<String, Object?> tvSettings;
  // False = a TV older than 1.25: it knows no place outside Türkiye.
  bool knowsAbroad = true;

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('prayer_tv/platform'),
          (MethodCall call) async => null,
        );
    await configureDependencies();
    getIt.allowReassignment = true;
    getIt.registerSingleton<RemoteMailboxInterface>(site);
    getIt.registerSingleton<RemoteStoreInterface>(phoneStore);
    getIt.registerSingleton<RemoteLanInterface>(site.lan);
  });

  /// The TV's minute: take the phone's change, keep it, report back.
  Future<RemoteInboxReadModel> tvMinute() async {
    final RemoteInboxReadModel inbox = await TakeRemoteUseCase(
      tvStore,
      site,
      ReadRemoteMessageUseCase(cipher),
      ListenLanUseCase(site.lan),
    )(now: DateTime.now(), force: true);
    tvSettings = SettingsMapRules.toMap(
      SettingsMapRules.merge(
        SettingsMapRules.fromMap(tvSettings, newId: () => 'tv'),
        inbox.patch,
      ),
    );
    await PublishRemoteUseCase(tvStore, cipher, site)(
      settings: <String, Object?>{
        ...tvSettings,
        if (knowsAbroad) SettingsMapRules.abroadKey: true,
      },
      label: 'PENDİK',
      now: DateTime.now(),
      force: true,
    );
    return inbox;
  }

  setUp(() async {
    knowsAbroad = true;
    site
      ..online = true
      ..seenAgo = Duration.zero;
    phoneStore.linked = const [];
    tvStore = FakeStore();
    tvSettings = SettingsMapRules.toMap(BoardSettingsReadModel.defaults);
    final String link = (await OpenPairingUseCase(tvStore, cipher, site)(
      now: DateTime.now(),
    ))!;
    await LinkTvUseCase(phoneStore, cipher, site)(link);
    await TakeRemoteUseCase(
      tvStore,
      site,
      ReadRemoteMessageUseCase(cipher),
      ListenLanUseCase(site.lan),
    )(now: DateTime.now(), force: true, apply: false);
    AnswerPhoneUseCase(tvStore)(tvStore.kept!.waiting.single.id, accept: true);
    await tvMinute();
  });

  Future<void> pumpPage(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: ManageTvPage(tvId: phoneStore.linked.single.tvId)),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> refresh(WidgetTester tester) async {
    await tester.tap(find.byTooltip(strings.tvRefresh));
    await tester.pump();
    await tester.pump();
  }

  Future<void> choose(WidgetTester tester, String label) async {
    final Finder list = find.descendant(
      of: find.byWidgetPredicate((Widget w) => w is ChoiceSheet),
      matching: find.byType(Scrollable),
    );
    for (int i = 0; i < 40 && list.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pumpAndSettle();
    }
    final Finder row = find.widgetWithText(ListTile, label);
    await tester.scrollUntilVisible(row.last, 200, scrollable: list);
    await tester.pumpAndSettle();
    await tester.tap(row.last);
    await tester.pumpAndSettle();
  }

  Future<void> openPlaces(WidgetTester tester) async {
    await pumpPage(tester, const Size(360, 640));
    final Finder row = find.text(strings.location('Pendik / İstanbul'));
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
  }

  testWidgets('a TV is moved abroad from the phone, with its time zone', (
    WidgetTester tester,
  ) async {
    await openPlaces(tester);
    await choose(tester, 'Almanya');
    await choose(tester, 'Berlin');
    await choose(tester, 'Berlin');
    final RemoteInboxReadModel inbox = await tvMinute();
    expect(SettingsMapRules.place(inbox.patch['place'])?.zone, 'Europe/Berlin');
  });

  testWidgets('an older TV is offered no other country', (
    WidgetTester tester,
  ) async {
    knowsAbroad = false;
    await tvMinute();
    await pumpPage(tester, const Size(360, 640));
    await refresh(tester);
    await openPlaces(tester);
    await choose(tester, 'Adana');
    expect(find.text('Almanya'), findsNothing);
  });

  for (final Size size in <Size>[const Size(360, 640), const Size(1280, 720)]) {
    final String on = '${size.width.toInt()}×${size.height.toInt()}';

    testWidgets('a colour is sent, then done on the TV on $on', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester, size);
      expect(find.text('PENDİK'), findsOneWidget, reason: 'the TV by name');
      expect(find.text(strings.manageDone), findsOneWidget);
      expect(find.text(strings.tvOnline), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'the screen fits');

      final String was = boardColorsCopy(BoardColorsEnum.navyGold);
      final BoardColorsEnum next = BoardColorsEnum.values.last;
      await tester.scrollUntilVisible(
        find.text(strings.colorTheme(was)),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.colorTheme(was)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(boardColorsCopy(next)).last);
      await tester.pumpAndSettle();
      debugPrint(phoneStore.linked.single.toString());
      debugPrint(
        tester
            .widgetList<Text>(find.byType(Text))
            .map((Text t) => t.data)
            .join(' | '),
      );
      expect(find.text(strings.tvBusy), findsOneWidget);
      expect(
        find.text(strings.colorTheme(boardColorsCopy(next))),
        findsOneWidget,
        reason: 'the phone shows its change at once',
      );

      final RemoteInboxReadModel inbox = await tvMinute();
      expect(inbox.patch, <String, Object?>{'colors': next.name});
      await refresh(tester);
      expect(find.text(strings.manageDone), findsOneWidget);
      expect(
        find.text(strings.colorTheme(boardColorsCopy(next))),
        findsOneWidget,
      );
    });

    // The phone wrote "Last heard from the TV" with the current time whenever the
    // site answered, though the TV had been off for days (2026-12-23).
    testWidgets('a TV that is off is shown offline, since when, on $on', (
      WidgetTester tester,
    ) async {
      site.seenAgo = const Duration(days: 3);
      await pumpPage(tester, size);
      final DateTime seen = phoneStore.linked.single.seenAt!.toLocal();
      expect(DateTime.now().difference(seen).inDays, 3);
      expect(
        find.text(strings.tvOfflineSince(DateCopy.moment(seen))),
        findsOneWidget,
      );
      expect(find.text(strings.tvOfflineWhy), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'the screen fits');

      await refresh(tester);
      expect(find.text(strings.tvOffline), findsOneWidget, reason: 'the note');
      expect(find.text(strings.tvHeard), findsNothing);

      site.seenAgo = const Duration(seconds: 20);
      await refresh(tester);
      expect(find.text(strings.tvOnline), findsOneWidget, reason: 'it is back');
      expect(find.text(strings.tvOfflineWhy), findsNothing);
    });

    testWidgets('the Quran is started and stopped from here on $on', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester, size);
      await tester.scrollUntilVisible(
        find.text(strings.quranStartOnTv),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.quranStartOnTv));
      await tester.pumpAndSettle();
      RemoteInboxReadModel inbox = await tvMinute();
      const BoardSettingsReadModel defaults = BoardSettingsReadModel.defaults;
      expect(inbox.patch, <String, Object?>{
        'design': defaults.quranDesign.name,
      });
      await refresh(tester);
      await tester.scrollUntilVisible(
        find.text(strings.quranStopOnTv),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.quranStopOnTv));
      await tester.pumpAndSettle();
      inbox = await tvMinute();
      expect(inbox.patch, <String, Object?>{
        'design': defaults.timesDesign.name,
      }, reason: 'back to the times screen it showed');
      expect(tester.takeException(), isNull);
    });

    testWidgets('what the TV reads is chosen here on $on', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester, size);
      final Finder row = find.textContaining(strings.quranReading('').trim());
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      final Finder yasin = find.textContaining(RegExp(r'^36\. '));
      await tester.scrollUntilVisible(
        yasin,
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(yasin);
      await tester.pumpAndSettle();
      final RemoteInboxReadModel inbox = await tvMinute();
      expect(inbox.patch['quranSurah'], 36);
      expect(inbox.patch['quranPassage'], -1, reason: 'the whole Quran');
      expect(
        inbox.patch['design'],
        BoardSettingsReadModel.defaults.quranDesign.name,
        reason: 'read at once',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('an announcement written here reaches the TV on $on', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester, size);
      await tester.enterText(find.byType(TextField), '  Cuma sohbeti 20:00  ');
      await tester.ensureVisible(find.text(strings.announcementSave));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.announcementSave));
      await tester.pump();
      await tester.pump();
      final RemoteInboxReadModel inbox = await tvMinute();
      expect(inbox.patch, <String, Object?>{
        'design': 'announcement',
        'announcement': 'Cuma sohbeti 20:00',
      }, reason: 'saved and shown, as on the TV');
      expect(tester.takeException(), isNull);
    });

    testWidgets('a slideshow made here reaches the TV on $on', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester, size);
      final Finder row = find.text(strings.slideshowMenu(strings.off));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      final Finder ayah = find.text(strings.designAyah);
      if (ayah.evaluate().isEmpty) {
        await tester.dragUntilVisible(
          ayah,
          find.byType(ListView),
          const Offset(0, -200),
        );
      }
      await tester.ensureVisible(ayah);
      await tester.pumpAndSettle();
      await tester.tap(ayah);
      await tester.pumpAndSettle();
      if (find.byType(ListView).evaluate().isNotEmpty) {
        await tester.drag(find.byType(ListView), const Offset(0, 3000));
        await tester.pumpAndSettle();
      }
      final Finder on = find.text(strings.slideshowMenu(strings.off));
      await tester.ensureVisible(on);
      await tester.pumpAndSettle();
      await tester.tap(on);
      await tester.pumpAndSettle();
      final Finder save = find.text(strings.slideshowSave);
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      await tester.pump();
      final RemoteInboxReadModel inbox = await tvMinute();
      expect(inbox.patch, <String, Object?>{
        'slideshow': <String, Object?>{
          'on': true,
          'slides': <Map<String, Object?>>[
            <String, Object?>{'d': 'ayah', 's': 10},
          ],
        },
      });
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a TV that removed the phone shows no settings', (
    WidgetTester tester,
  ) async {
    tvStore.kept = tvStore.kept!.copyWith(
      phones: const [],
      gone: tvStore.kept!.phones,
    );
    await tvMinute();
    await pumpPage(tester, const Size(360, 640));
    expect(find.text(strings.manageLook), findsNothing);
    expect(find.text(strings.tvRemoved), findsOneWidget);
  });
}
