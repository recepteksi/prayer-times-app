import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_passage_read_model.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/passage_view.dart';

/// Every daily verse, hadith and prayer fits its box whole, as the board draws
/// it: in Turkish, in Roboto. On 2026-12-18 the hadith was measured without the
/// locale, 6 px short, and its last line was cut on phones and the TV.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const List<Size> boxes = <Size>[
    Size(664, 442.1),
    Size(560, 300),
    Size(900, 260),
  ];

  final List<DailyPassageReadModel> passages = <DailyPassageReadModel>[
    for (final Object? day
        in (jsonDecode(File('assets/data/daily.json').readAsStringSync())
                as Map<String, Object?>)['days']!
            as List<Object?>)
      for (final String part in <String>['verse', 'hadith', 'dua'])
        if ((day! as Map<String, Object?>)[part]
            case final Map<String, Object?> p)
          DailyPassageReadModel(
            text: p['tr']! as String,
            reference: p['ref'] as String? ?? '',
            arabic: p['ar'] as String?,
          ),
  ];

  setUpAll(() async {
    final FontLoader roboto = FontLoader('Roboto');
    for (final String w in <String>['Light', 'Regular']) {
      roboto.addFont(
        File('web/fonts/Roboto-$w.ttf')
            .readAsBytes()
            .then(ByteData.sublistView),
      );
    }
    await roboto.load();
    await (FontLoader('packages/quran_sync/AmiriQuran')..addFont(
          File('../quran_sync/assets/fonts/AmiriQuran-Regular.ttf')
              .readAsBytes()
              .then(ByteData.sublistView),
        ))
        .load();
  });

  testWidgets('every daily passage fits its box whole, in Turkish', (
    WidgetTester tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1000, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final Size box in boxes) {
      for (final DailyPassageReadModel p in passages) {
        await tester.pumpWidget(
          Localizations(
            locale: const Locale('tr'),
            delegates: const <LocalizationsDelegate<Object>>[
              DefaultWidgetsLocalizations.delegate,
            ],
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: DefaultTextStyle(
                style: const TextStyle(fontFamily: 'Roboto'),
                child: Center(
                  child: SizedBox.fromSize(
                    size: box,
                    child: PassageView(p, textSize: 30),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: '${p.reference} in $box',
        );
      }
    }
  });
}
