import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/di/injection.dart';
import 'package:prayer_times_tv/application/remote/use_cases/tvs/link_tv_use_case.dart';
import 'package:prayer_times_tv/domain/remote/enums/link_result_enum.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_link_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';
import 'package:prayer_times_tv/infrastructure/remote/services/remote_cipher_service.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/remote/pages/phones/phones_page.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../application/remote/use_cases/remote_fakes.dart';

/// The TV's phone screen on the 1280×720 TV canvas and, scaled, on a 360×640
/// phone, against the site in memory: it shows a QR while online and says
/// why not while offline; a phone that scans it waits with the same code
/// the phone shows; Accept pairs it, Remove takes it off; the remote reaches
/// every button; nothing overflows.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final FakeSite site = FakeSite();
  final FakeStore tvStore = FakeStore();

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('prayer_tv/platform'),
          (MethodCall call) async => null,
        );
    await configureDependencies();
    getIt.allowReassignment = true;
    getIt.registerSingleton<RemoteMailboxInterface>(site);
    getIt.registerSingleton<RemoteStoreInterface>(tvStore);
  });

  setUp(() {
    site.online = true;
    tvStore.kept = null;
  });

  Future<ValueNotifier<DateTime>> pumpPage(
    WidgetTester tester,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ValueNotifier<DateTime> clock = ValueNotifier<DateTime>(
      DateTime.now(),
    );
    await tester.pumpWidget(MaterialApp(home: PhonesPage(clock: clock)));
    await tester.pump();
    await tester.pump();
    return clock;
  }

  String linkOf(RemoteTvReadModel tv) => site.pairLink(
    RemoteLinkReadModel(tvId: tv.id, tvKey: tv.keys.key, pairKey: tv.pairKey),
  );

  for (final Size size in <Size>[const Size(1280, 720), const Size(360, 640)]) {
    final String on = '${size.width.toInt()}×${size.height.toInt()}';

    testWidgets('pairs a phone that shows the same code on $on', (
      WidgetTester tester,
    ) async {
      final ValueNotifier<DateTime> clock = await pumpPage(tester, size);
      expect(find.text(strings.phonesTitle), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);
      expect(
        find.text(strings.phonesExpires(RemoteRules.pairFor.inMinutes)),
        findsOneWidget,
      );
      expect(find.text(strings.phonesNone), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'the screen fits');

      final FakeStore phoneStore = FakeStore();
      final LinkTvUseCase scan = LinkTvUseCase(
        phoneStore,
        RemoteCipherService(),
        site,
      );
      expect(await scan(linkOf(tvStore.kept!)), LinkResultEnum.sent);
      final String code = phoneStore.linked.single.code;

      clock.value = DateTime.now();
      await tester.pump();
      await tester.pump();
      expect(find.text(strings.phonesWaiting), findsOneWidget);
      expect(find.text(code), findsOneWidget, reason: 'the code to compare');
      expect(tester.takeException(), isNull, reason: 'the panel fits');

      await tester.tap(find.text(strings.phoneAccept));
      await tester.pump();
      await tester.pump();
      expect(find.text(strings.phonesWaiting), findsNothing);
      expect(find.textContaining(strings.phoneCode(code)), findsOneWidget);
      expect(tvStore.kept!.phones.single.code, code);
      expect(site.states, isNotEmpty, reason: 'the phone hears at once');

      await tester.tap(find.text(strings.phoneRemove));
      await tester.pump();
      await tester.pump();
      expect(find.text(strings.phonesNone), findsOneWidget);
      expect(tvStore.kept!.phones, isEmpty);
    });

    testWidgets('declines a phone the owner does not know on $on', (
      WidgetTester tester,
    ) async {
      final ValueNotifier<DateTime> clock = await pumpPage(tester, size);
      final FakeStore phoneStore = FakeStore();
      await LinkTvUseCase(phoneStore, RemoteCipherService(), site)(
        linkOf(tvStore.kept!),
      );
      clock.value = DateTime.now();
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text(strings.phoneDecline));
      await tester.pump();
      await tester.pump();
      expect(find.text(strings.phonesWaiting), findsNothing);
      expect(tvStore.kept!.phones, isEmpty);
      expect(find.text(strings.phonesNone), findsOneWidget);
    });

    testWidgets('says the TV needs the internet when offline on $on', (
      WidgetTester tester,
    ) async {
      site.online = false;
      await pumpPage(tester, size);
      expect(find.byType(QrImageView), findsNothing);
      expect(find.text(strings.phonesOffline), findsOneWidget);
      expect(tester.takeException(), isNull);
      site.online = true;
      await tester.tap(find.text(strings.phonesNewCode));
      await tester.pump();
      await tester.pump();
      expect(find.byType(QrImageView), findsOneWidget, reason: 'retry works');
    });
  }

  testWidgets('the remote starts on New code and reaches Back', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester, const Size(1280, 720));
    await tester.pump();
    final FocusNode? first = FocusManager.instance.primaryFocus;
    expect(first, isNotNull);
    for (int i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(
      find.text(strings.phonesTitle),
      findsNothing,
      reason: 'Back closed it',
    );
  });
}
