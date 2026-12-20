import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:quran_sync/quran_sync.dart';

/// The Quran feature's numbers and its label rule.
///
/// [passageLabel] names a passage as the menus show it: "Bakara 1-5",
/// "İsrâ 31-40, 78-84", "Tâhâ 124-132 · Lokmân 1-5", "Cuma" (a whole surah
/// by its name alone); `surahName` gives a surah's name, `ayahCount` its
/// length.
///
/// [recordedPassages] is a reciter's passage list: one passage per recording
/// of a passage only (an aşr), its clips sharing the recording's name; in
/// Mushaf order. A reciter without such recordings has none; [passagesOf]
/// finds the reciter by id first (a phone lists the TV's passages). [ownCopies]
/// are the quran.com recitations hosted as our own downloads (Alafasy,
/// Husary, Minshawi), so quran.com's are not listed twice.
abstract final class QuranRules {
  static const int surahCount = 114;

  static const List<int> ownCopies = <int>[7, 6, 9];

  static String passageLabel(
    Passage passage,
    String Function(int surah) surahName,
    int Function(int surah) ayahCount,
  ) {
    final List<String> parts = <String>[];
    int? last;
    for (final AyahRange r in passage.ranges) {
      final bool whole = r.from == 1 && r.to == ayahCount(r.surah);
      final String span = r.from == r.to ? '${r.from}' : '${r.from}-${r.to}';
      if (r.surah == last && parts.isNotEmpty) {
        parts[parts.length - 1] += ', $span';
      } else {
        parts.add(whole ? surahName(r.surah) : '${surahName(r.surah)} $span');
      }
      last = r.surah;
    }
    return parts.join(' · ');
  }

  static List<Passage> passagesOf(AudioCatalog catalog, String? reciterId) =>
      switch (catalog.reciter(reciterId ?? CharConstants.empty)) {
        final Reciter r => recordedPassages(r.clips),
        null => const <Passage>[],
      };

  static List<Passage> recordedPassages(List<Clip> clips) {
    final Map<String, List<AyahRange>> byName = <String, List<AyahRange>>{};
    for (final Clip c in clips) {
      final String? name = c.passage;
      if (name == null) continue;
      (byName[name] ??= <AyahRange>[]).add(AyahRange(c.surah, c.from, c.to));
    }
    int order(AyahRange a, AyahRange b) => a.surah != b.surah
        ? a.surah.compareTo(b.surah)
        : a.from.compareTo(b.from);
    final List<Passage> out = <Passage>[
      for (final List<AyahRange> ranges in byName.values)
        Passage(ranges..sort(order)),
    ];
    return out
      ..sort((Passage a, Passage b) => order(a.ranges.first, b.ranges.first));
  }

  static int downloadOrder(int surah, int first) =>
      surah >= first ? surah - first : surah + surahCount;
}
