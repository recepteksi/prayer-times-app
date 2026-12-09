import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/main.dart' as app;

/// Not a test of behaviour: a paced walk through the app's typical flow on a
/// phone, run while the simulator screen is recorded for App Review.
void main() {
  final IntegrationTestWidgetsFlutterBinding binding =
      IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> pause(WidgetTester tester, num seconds) async {
    for (int i = 0; i < seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder f, {num wait = 2.5}) async {
    await tester.tap(f.hitTestable().first);
    await pause(tester, wait);
  }

  Future<void> close(WidgetTester tester) async {
    final Finder f = find.text('Kapat').hitTestable();
    if (f.evaluate().isNotEmpty) await tap(tester, f, wait: 2.5);
  }

  Future<void> swipe(WidgetTester tester) async {
    final Size size = tester.view.physicalSize / tester.view.devicePixelRatio;
    await tester.flingFrom(
      Offset(size.width * 0.8, size.height * 0.45),
      Offset(-size.width * 0.6, 0),
      1500,
    );
    await pause(tester, 2.5);
  }

  testWidgets('App Review walkthrough', (WidgetTester tester) async {
    await app.main();
    await pause(tester, 6);

    // Screen designs: swipe through all of them.
    for (int i = 0; i < 7; i++) {
      await swipe(tester);
    }

    // Settings: colour theme, then the location (province, district).
    await tap(tester, find.byIcon(Icons.settings_outlined));
    await tap(tester, find.textContaining('Renk teması'), wait: 2);
    await tap(tester, find.textContaining('Renk teması'), wait: 2);
    await tap(tester, find.textContaining('Konum: '));
    await tap(tester, find.text('İstanbul'));
    await tap(tester, find.text('Kartal'), wait: 6);
    await close(tester);

    // Quran tab: read and play, next ayah, Quran menu.
    await tap(tester, find.byIcon(Icons.menu_book), wait: 4);
    await tap(tester, find.byIcon(Icons.play_circle_filled), wait: 14);
    await tap(tester, find.byIcon(Icons.skip_next), wait: 8);
    await tap(tester, find.byIcon(Icons.pause_circle_filled), wait: 2);
    await tap(tester, find.byIcon(Icons.menu_book_outlined), wait: 4);
    await close(tester);

    // Back to the times.
    await tap(tester, find.byIcon(Icons.schedule), wait: 5);
  });
}
