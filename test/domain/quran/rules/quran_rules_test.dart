import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/quran/rules/quran_rules.dart';
import 'package:quran_sync/quran_sync.dart';

/// A reciter's passages are its own aşr recordings, in Mushaf order; one
/// recording over two surahs is one passage; whole-surah files add none.
void main() {
  Clip clip(int s, int from, int to, [String? passage]) => Clip(
    surah: s,
    from: from,
    to: to,
    file: null,
    url: null,
    offset: 0,
    basmalaEnd: null,
    ayahs: const <AyahTiming>[],
    passage: passage,
  );

  test('passages come from the recordings only', () {
    final List<Passage> p = QuranRules.recordedPassages(<Clip>[
      clip(59, 18, 24, 'asr_059'),
      clip(40, 1, 3, 'asr_039_040'),
      clip(39, 73, 75, 'asr_039_040'),
      clip(2, 1, 286),
    ]);
    expect(p.map((Passage x) => x.spec), <String>[
      '39:73-75,40:1-3',
      '59:18-24',
    ]);
  });

  test('a reciter without aşr recordings has no passages', () {
    expect(QuranRules.recordedPassages(<Clip>[clip(1, 1, 7)]), isEmpty);
  });
}
