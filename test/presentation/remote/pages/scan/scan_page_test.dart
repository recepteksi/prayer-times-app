import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/remote/pages/scan/scan_page.dart';

/// The camera screen on a 360×640 phone and a 1280×720 window. Tests have no
/// camera, so it must say so (allow the camera, or paste the code) instead of
/// failing, and close with no code.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.steenbakker.mobile_scanner/scanner/method'),
          (MethodCall call) async =>
              throw PlatformException(code: 'MOBILE_SCANNER_GENERIC_ERROR'),
        );
  });

  for (final Size size in <Size>[const Size(360, 640), const Size(1280, 720)]) {
    final String on = '${size.width.toInt()}×${size.height.toInt()}';

    testWidgets('without a camera it says so and closes with no code on $on', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      String? read = 'unset';
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () async => read = await ScanPage.open(context),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(strings.tvsScan), findsOneWidget);
      expect(find.text(strings.tvsNoCamera), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(read, isNull);
    });
  }
}
