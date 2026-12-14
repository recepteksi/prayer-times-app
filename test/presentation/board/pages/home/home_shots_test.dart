import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/di/injection.dart';
import 'package:prayer_times_tv/application/times/use_cases/load_times_use_case.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/presentation/prayer_times_app.dart';

/// Not a check: writes a PNG of every design and the menu to `SHOTS_DIR`
/// (`SHOTS_PHONE=1`: a 430×932 phone, reported as a touch phone — not a TV —
/// so the phone layout shows, plus the settings sheet opened by its icon,
/// the place picker in it, and the board after a tap outside) for a
/// visual review. `SHOTS_PHOTO=<folder with test-l.jpg and test-p.jpg>`
/// shows that photo as the background (it is copied into a temporary app
/// folder, as if it had been downloaded).
/// `SHOTS_DIR=/some/dir flutter test test/presentation/board/pages/home/home_shots_test.dart`
void main() {
  final String? out = Platform.environment['SHOTS_DIR'];
  testWidgets('screenshots', (WidgetTester tester) async {
    if (out == null) return;
    const String fonts =
        'web/fonts'; // the repo's own copy (CI has no Flutter font cache)
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.ryanheise.just_audio.methods'),
      (MethodCall call) async => <String, Object?>{},
    );
    final bool phone = Platform.environment['SHOTS_PHONE'] == '1';
    final String? photo = Platform.environment['SHOTS_PHOTO'];
    final String? filesDir = photo == null
        ? null
        : Directory.systemTemp.createTempSync('shots').path;
    if (photo != null) {
      Directory('$filesDir/backgrounds').createSync(recursive: true);
      for (final String side in <String>['l', 'p']) {
        File('$photo/test-$side.jpg')
            .copySync('$filesDir/backgrounds/test-$side.jpg');
      }
    }
    if (filesDir != null && !phone) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('prayer_tv/platform'),
        (MethodCall call) async => call.method == 'filesDir' ? filesDir : null,
      );
    }
    if (phone) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('prayer_tv/platform'),
        (MethodCall call) async => switch (call.method) {
          'status' => <String, Object?>{'tv': false, 'version': '1.9.3'},
          'isOnline' => false,
          'filesDir' => filesDir,
          _ => null,
        },
      );
    }
    await tester.runAsync(() async {
      final FontLoader roboto = FontLoader('Roboto');
      for (final String w in <String>[
        'Thin',
        'Light',
        'Regular',
        'Medium',
        'Bold',
      ]) {
        roboto.addFont(
          File('$fonts/Roboto-$w.ttf').readAsBytes().then(ByteData.sublistView),
        );
      }
      await roboto.load();
      await (FontLoader('MaterialIcons')..addFont(
            File('$fonts/MaterialIcons-Regular.otf')
                .readAsBytes()
                .then(ByteData.sublistView),
          ))
          .load();
      await (FontLoader('packages/quran_sync/AmiriQuran')..addFont(
            File('../quran_sync/assets/fonts/AmiriQuran-Regular.ttf')
                .readAsBytes()
                .then(ByteData.sublistView),
          ))
          .load();
      await configureDependencies();
      await getIt<LoadTimesUseCase>()(now: DateTime.now());
    });
    final Size view = phone ? const Size(860, 1864) : const Size(1280, 720);
    tester.view.physicalSize = view;
    tester.view.devicePixelRatio = phone ? 2 : 1;
    addTearDown(tester.view.reset);
    Future<void> shot(String name) => tester.runAsync(() async {
      final OffsetLayer layer =
          tester.binding.rootElement!.renderObject!.debugLayer! as OffsetLayer;
      final ui.Image img = await layer.toImage(Offset.zero & view);
      final ByteData? bytes = await img.toByteData(
        format: ui.ImageByteFormat.png,
      );
      File('$out/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });

    for (final ScreenDesignEnum design in ScreenDesignEnum.values) {
      final BoardSettingsReadModel s = BoardSettingsReadModel.defaults
          .withDesign(design)
          .copyWith(background: photo == null ? null : 'test');
      await tester.pumpWidget(const SizedBox());
      getIt<SettingsRepositoryInterface>().write(s);
      await tester.pumpWidget(
        PrayerTimesApp(key: ValueKey<Object>(s), language: s.language),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(seconds: 3));
      final Object? e = tester.takeException();
      if (e != null) debugPrint('OVERFLOW $design: $e');
      await shot('${design.index + 1}_${design.name}');
    }
    if (phone) {
      await tester.tap(find.byTooltip('Ayarlar'));
    } else {
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
    }
    await tester.pump(const Duration(seconds: 1));
    await shot('10_menu');
    if (phone) {
      await tester.tap(find.textContaining('Konum: '));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(seconds: 1));
      await shot('11_place');
      await tester.tapAt(const Offset(215, 20));
      await tester.pump(const Duration(seconds: 1));
      await shot('12_closed_by_outside_tap');
    }
    await tester.pumpWidget(const SizedBox());
  });
}
