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
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_map_rules.dart';
import 'package:prayer_times_tv/infrastructure/remote/services/remote_cipher_service.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/remote/pages/scan/scan_page.dart';
import 'package:prayer_times_tv/presentation/remote/pages/tvs/tvs_page.dart';

import '../../../../application/remote/use_cases/remote_fakes.dart';

/// The phone's TV list on a 360×640 phone and on a 1280×720 window, against
/// the site in memory and a TV made of its own use cases: a TV's link opened
/// in the app asks to pair and shows the code to compare; once the TV accepts,
/// Refresh shows it linked under its place's name; it can be named on the
/// phone (the place stays under the name); it says whether the TV is online,
/// asked again when the app comes back; removing it (tapped twice)
/// tells the TV; a pasted link that is not a TV's is refused; no internet is
/// said plainly.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final FakeSite site = FakeSite();
  final FakeStore phoneStore = FakeStore();
  final RemoteCipherService cipher = RemoteCipherService();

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
  });

  setUp(() {
    site
      ..online = true
      ..seenAgo = Duration.zero;
    phoneStore.linked = const [];
  });

  Future<void> pumpPage(WidgetTester tester, Size size, {String? link}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: TvsPage(link: link)));
    await tester.pump();
    await tester.pump();
  }

  for (final Size size in <Size>[const Size(360, 640), const Size(1280, 720)]) {
    final String on = '${size.width.toInt()}×${size.height.toInt()}';

    testWidgets('pairs, shows the TV linked, removes it on $on', (
      WidgetTester tester,
    ) async {
      final FakeStore tvStore = FakeStore();
      final String link = (await OpenPairingUseCase(tvStore, cipher, site)(
        now: DateTime.now(),
      ))!;
      await pumpPage(tester, size, link: link);
      final String code = phoneStore.linked.single.code;
      expect(find.text(strings.tvsSent(code)), findsOneWidget);
      await tester.dragUntilVisible(
        find.text(strings.tvWaiting(code)),
        find.byType(ListView),
        const Offset(0, -100),
      );
      expect(find.text(strings.tvWaiting(code)), findsOneWidget);
      expect(
        find.text(strings.settings),
        findsNothing,
        reason: 'not linked yet',
      );
      expect(tester.takeException(), isNull);

      await TakeRemoteUseCase(
        tvStore,
        site,
        ReadRemoteMessageUseCase(cipher),
        ListenLanUseCase(site.lan),
      )(now: DateTime.now(), force: true, apply: false);
      expect(tvStore.kept!.waiting.single.code, code, reason: 'same code');
      AnswerPhoneUseCase(tvStore)(
        tvStore.kept!.waiting.single.id,
        accept: true,
      );
      await PublishRemoteUseCase(tvStore, cipher, site)(
        settings: SettingsMapRules.toMap(BoardSettingsReadModel.defaults),
        label: 'PENDİK',
        now: DateTime.now(),
        force: true,
      );

      await tester.tap(find.byTooltip(strings.tvRefresh));
      await tester.pump();
      await tester.pump();
      expect(find.text('PENDİK'), findsOneWidget);
      expect(find.text(strings.tvLinked), findsOneWidget);
      expect(find.text(strings.tvOnline), findsOneWidget);

      site.seenAgo = const Duration(hours: 9);
      <AppLifecycleState>[
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(tester.binding.handleAppLifecycleStateChanged);
      await tester.pump();
      await tester.pump();
      expect(
        find.textContaining(strings.tvOffline),
        findsOneWidget,
        reason: 'back in the app: asked again',
      );
      site.online = false;
      await tester.tap(find.byTooltip(strings.tvRefresh));
      await tester.pump();
      await tester.pump();
      expect(find.text(strings.tvNotChecked), findsOneWidget);
      site.online = true;
      expect(find.text(strings.settings), findsOneWidget);

      await tester.ensureVisible(find.text(strings.tvName));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.tvName));
      await tester.pump();
      await tester.enterText(find.byType(TextField).last, '  Hall 2 ');
      await tester.ensureVisible(find.text(strings.tvNameSave));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.tvNameSave));
      await tester.pump();
      expect(find.text('Hall 2'), findsOneWidget);
      expect(find.text('PENDİK'), findsOneWidget, reason: 'place under it');
      expect(phoneStore.linked.single.name, 'Hall 2');
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text(strings.tvForget));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.tvForget));
      await tester.pump();
      expect(phoneStore.linked, hasLength(1), reason: 'one tap is not enough');
      await tester.ensureVisible(find.text(strings.tvForgetSure));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.tvForgetSure));
      await tester.pump();
      await tester.pump();
      expect(find.text(strings.tvsNone), findsOneWidget);
      await TakeRemoteUseCase(
        tvStore,
        site,
        ReadRemoteMessageUseCase(cipher),
        ListenLanUseCase(site.lan),
      )(now: DateTime.now(), force: true, apply: false);
      expect(tvStore.kept!.phones, isEmpty, reason: 'the TV was told');
    });

    testWidgets('opens the camera screen inside the app on $on', (
      WidgetTester tester,
    ) async {
      final String code = (await OpenPairingUseCase(FakeStore(), cipher, site)(
        now: DateTime.now(),
      ))!;
      expect(code, isNot(contains('://')), reason: 'the QR is no web address');
      await pumpPage(tester, size);
      await tester.tap(find.text(strings.tvsScan));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ScanPage), findsOneWidget);
      expect(phoneStore.linked, isEmpty, reason: 'nothing read yet');
    });

    testWidgets('refuses a pasted text that is no TV link on $on', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester, size);
      expect(find.text(strings.tvsNone), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'https://example.com/x');
      await tester.tap(find.text(strings.tvsAdd));
      await tester.pump();
      await tester.pump();
      expect(find.text(strings.tvsBadLink), findsOneWidget);
      expect(phoneStore.linked, isEmpty);
    });

    testWidgets('says when the internet is missing on $on', (
      WidgetTester tester,
    ) async {
      final String link = (await OpenPairingUseCase(FakeStore(), cipher, site)(
        now: DateTime.now(),
      ))!;
      site.online = false;
      await pumpPage(tester, size, link: link);
      expect(find.text(strings.tvsOffline), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
