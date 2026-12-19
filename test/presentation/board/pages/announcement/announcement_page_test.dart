import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/di/injection.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/presentation/board/pages/announcement/announcement_page.dart';

/// The TV's announcement editor on the 1280×720 TV canvas and, scaled, on a
/// 360×640 phone: it fits, the remote reaches the buttons from the text box,
/// saving keeps the text and goes back, phones get a QR code and a code. The
/// text is measured with the real font, as on the TV. The site is never reached (no network in tests: a phone-linked save waits).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final FontLoader roboto = FontLoader('Roboto');
    for (final String w in <String>['Light', 'Regular', 'Medium']) {
      roboto.addFont(
        File('web/fonts/Roboto-$w.ttf')
            .readAsBytes()
            .then(ByteData.sublistView),
      );
    }
    await roboto.load();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('prayer_tv/platform'),
          (MethodCall call) async => null,
        );
    await configureDependencies();
  });

  SettingsRepositoryInterface settings() =>
      getIt<SettingsRepositoryInterface>();

  Future<void> pumpEditor(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) => Center(
            child: TextButton(
              onPressed: () => AnnouncementPage.open(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  for (final Size size in <Size>[const Size(1280, 720), const Size(360, 640)]) {
    testWidgets('editor fits and saves on ${size.width}×${size.height}', (
      WidgetTester tester,
    ) async {
      settings().write(BoardSettingsReadModel.defaults);
      await pumpEditor(tester, size);
      expect(tester.takeException(), isNull);
      expect(find.text('Duyuruyu kaldır'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isTrue,
        reason: 'a new announcement starts in the text box',
      );
      await tester.enterText(find.byType(TextField), 'Cuma sohbeti 20:00');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget, reason: 'save goes back');
      expect(settings().read().announcement, 'Cuma sohbeti 20:00');

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Duyuruyu kaldır'), findsOneWidget);
      await tester.tap(find.text('Telefondan yönetim: Kapalı'));
      await tester.pump();
      final String code = settings().read().announceCode;
      expect(code, hasLength(10));
      expect(find.text('Telefondan yönetim: Açık'), findsOneWidget);
      expect(
        find.text('Kod: ${code.substring(0, 5)} ${code.substring(5)}'),
        findsOneWidget,
      );
      expect(find.textContaining('/duyuru?c=$code'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'the QR side fits');
      await tester.tap(find.text('Telefondan yönetim: Açık'));
      await tester.pump();
      expect(settings().read().announceCode, isEmpty);
      await tester.tap(find.text('Duyuruyu kaldır'));
      await tester.pumpAndSettle();
      expect(settings().read().hasAnnouncement, isFalse);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
