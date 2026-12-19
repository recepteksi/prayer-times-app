import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/di/injection.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slide_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slideshow_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/slideshow/slideshow_page.dart';

/// The slideshow editor on the 1280×720 TV and on a 360×640 phone: it fits,
/// the switch has the focus first, screens are added, a duration chosen, the
/// order changed, and saving keeps it in the settings; a paired phone gets
/// the slideshow back instead of saving here.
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

  const String opener = 'open';

  Future<void> pumpEditor(
    WidgetTester tester,
    Size size, {
    SlideshowReadModel? remote,
    ValueChanged<SlideshowReadModel?>? got,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) => Center(
            child: TextButton(
              onPressed: () async {
                final SlideshowReadModel? saved = await SlideshowPage.open(
                  context,
                  remote: remote,
                  announcement: false,
                );
                got?.call(saved);
              },
              child: const Text(opener),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text(opener));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final Finder list = find.byType(ListView);
    if (find.text(text).evaluate().isEmpty && list.evaluate().isNotEmpty) {
      await tester.drag(list, const Offset(0, 3000));
      await tester.pumpAndSettle();
    }
    if (find.text(text).evaluate().isEmpty && list.evaluate().isNotEmpty) {
      await tester.dragUntilVisible(
        find.text(text),
        list,
        const Offset(0, -200),
      );
    }
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  for (final Size size in <Size>[const Size(1280, 720), const Size(360, 640)]) {
    testWidgets('slides are added, timed, ordered and saved on '
        '${size.width}×${size.height}', (WidgetTester tester) async {
      settings().write(BoardSettingsReadModel.defaults);
      await pumpEditor(tester, size);
      expect(tester.takeException(), isNull);
      final String off = strings.slideshowMenu(strings.off);
      expect(find.text(off), findsOneWidget);
      expect(
        Focus.of(tester.element(find.text(off))).hasFocus,
        isTrue,
        reason: 'the switch has the focus first',
      );
      expect(find.text(strings.slideshowEmpty), findsOneWidget);
      await tapText(tester, strings.designAyah);
      await tapText(tester, strings.designHadith);
      if (find.byType(ListView).evaluate().isNotEmpty) {
        await tester.drag(find.byType(ListView), const Offset(0, 3000));
        await tester.pumpAndSettle();
      }
      expect(
        find.text(strings.slideshowMenu(strings.off)),
        findsOneWidget,
        reason: 'adding a slide leaves the show off (owner 2026-12-19)',
      );
      await tapText(tester, strings.slideshowMenu(strings.off));
      await tapText(tester, strings.slideshowSeconds(30));
      await tapText(tester, strings.slideshowUp);
      expect(tester.takeException(), isNull);
      await tapText(tester, strings.slideshowSave);
      expect(find.text(opener), findsOneWidget, reason: 'save goes back');
      expect(
        settings().read().slideshow,
        const SlideshowReadModel(
          on: true,
          slides: <SlideReadModel>[
            SlideReadModel(ScreenDesignEnum.hadith, 30),
            SlideReadModel(ScreenDesignEnum.ayah, 10),
          ],
        ),
      );
    });
  }

  testWidgets(
    'a paired phone gets the slideshow back, the phone saves nothing',
    (WidgetTester tester) async {
      settings().write(BoardSettingsReadModel.defaults);
      SlideshowReadModel? back;
      await pumpEditor(
        tester,
        const Size(360, 640),
        remote: const SlideshowReadModel(
          on: true,
          slides: <SlideReadModel>[SlideReadModel(ScreenDesignEnum.clock, 5)],
        ),
        got: (SlideshowReadModel? s) => back = s,
      );
      expect(
        find.text(strings.designAnnouncement),
        findsNothing,
        reason: 'no announcement on that TV: its screen is not offered',
      );
      await tapText(tester, strings.slideshowMenu(strings.on));
      await tapText(tester, strings.slideshowSave);
      expect(back?.on, isFalse);
      expect(back?.slides.single.design, ScreenDesignEnum.clock);
      expect(settings().read().slideshow, SlideshowReadModel.off);
    },
  );
}
