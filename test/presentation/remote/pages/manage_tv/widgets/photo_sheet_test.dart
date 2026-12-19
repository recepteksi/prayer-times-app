import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/background/enums/background_category_enum.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/photo_sheet.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/photo_tile.dart';

// The phone picks the TV's background by its picture (owner 2026-12-19:
// "there should be photos"), on a phone and on a wide screen.
void main() {
  BackgroundOptionReadModel photo(
    String id,
    BackgroundCategoryEnum category,
    String name,
  ) => BackgroundOptionReadModel(
    id: id,
    category: category,
    nameTr: name,
    nameEn: '$name (en)',
    credit: '',
    previewUrl: '',
    landscapeUrl: '',
    portraitUrl: '',
  );

  final List<BackgroundOptionReadModel> options = <BackgroundOptionReadModel>[
    photo('bosphorus', BackgroundCategoryEnum.mosque, 'Boğaz'),
    photo(
      'sunset',
      BackgroundCategoryEnum.mosque,
      'Gün batımında uzun adı olan bir cami silueti, iki satıra sığmayan',
    ),
    photo('lake', BackgroundCategoryEnum.nature, 'Göl'),
  ];

  for (final Size size in <Size>[const Size(360, 640), const Size(1280, 720)]) {
    testWidgets('photos by group, the chosen one marked, a tap picks it '
        '(${size.width.toInt()}×${size.height.toInt()})', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final List<String> asked = <String>[];
      String? picked = 'none';
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () async {
                picked = await PhotoSheet.pick(
                  context,
                  options: options,
                  current: 'lake',
                  preview: (BackgroundOptionReadModel o) async {
                    asked.add(o.id);
                    return null as Uint8List?;
                  },
                  english: false,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(strings.backgroundSky), findsOneWidget);
      expect(find.text('Boğaz'), findsOneWidget);
      expect(asked, <String>['bosphorus', 'sunset', 'lake']);
      final PhotoTile lake = tester.widget<PhotoTile>(
        find.ancestor(of: find.text('Göl'), matching: find.byType(PhotoTile)),
      );
      expect(lake.chosen, isTrue, reason: 'the TV\'s photo is marked');
      expect(tester.takeException(), isNull, reason: 'a long name wraps');
      await tester.tap(find.text('Boğaz'));
      await tester.pumpAndSettle();
      expect(picked, 'bosphorus');
    });
  }
}
