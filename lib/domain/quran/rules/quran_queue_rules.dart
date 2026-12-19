import 'package:prayer_times_tv/domain/quran/enums/repeat_mode_enum.dart';
import 'package:prayer_times_tv/domain/quran/rules/listening_rules.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:quran_sync/quran_sync.dart';

/// What the player reads, from the saved settings. [build]: the whole Quran
/// (every surah, starting at the saved surah and ayah) or the reciter's
/// passages (starting at the saved passage, then the ones after it, round);
/// `owner` says which surah or passage each range belongs to, `start` is the
/// range to begin with and `from` its ayah — a reading that starts inside
/// the saved repeat range starts at the range's first ayah. [repeatOf]: the
/// repeater as the settings hold it. [withReciter]: a new reciter keeps the
/// passage when it recorded it too (`passages` null: the whole Quran is read,
/// nothing to keep); else the whole Quran is read from where it started.
abstract final class QuranQueueRules {
  static ({List<AyahRange> queue, List<int> owner, int start, int from}) build(
    BoardSettingsReadModel s,
    QuranText text,
    List<Passage> passages, {
    required bool whole,
  }) {
    final List<AyahRange> queue = <AyahRange>[];
    final List<int> owner = <int>[];
    int start = 0;
    int from = 1;
    if (whole) {
      final int first = s.quranSurah.clamp(1, text.surahs.length);
      for (final SurahInfo surah in text.surahs) {
        queue.add(AyahRange(surah.number, 1, surah.ayahCount));
        owner.add(surah.number);
      }
      start = first - 1;
      from = s.quranAyah.clamp(1, text.ayahCount(first));
    } else {
      final int first = s.quranPassage.clamp(0, passages.length - 1);
      for (int k = 0; k < passages.length; k++) {
        final int i = (first + k) % passages.length;
        for (final AyahRange r in passages[i].ranges) {
          queue.add(r);
          owner.add(i);
        }
      }
      final int at = passages[first].ranges.indexWhere(
        (AyahRange r) => r.contains(s.quranSurah, s.quranAyah),
      );
      if (at >= 0) {
        start = at;
        from = s.quranAyah;
      }
    }
    if (inRange(s, queue[start].surah, from)) from = s.quranRepeatFrom;
    return (queue: queue, owner: owner, start: start, from: from);
  }

  static bool inRange(BoardSettingsReadModel s, int surah, int ayah) =>
      s.quranRepeat == RepeatModeEnum.range &&
      s.quranRepeatSurah == surah &&
      ayah >= s.quranRepeatFrom &&
      ayah <= s.quranRepeatTo;

  static QuranRepeat repeatOf(BoardSettingsReadModel s) => QuranRepeat(
    switch (s.quranRepeat) {
      RepeatModeEnum.off => QuranRepeatMode.off,
      RepeatModeEnum.ayah => QuranRepeatMode.ayah,
      RepeatModeEnum.range => QuranRepeatMode.range,
      RepeatModeEnum.all => QuranRepeatMode.all,
    },
    surah: s.quranRepeatSurah,
    from: s.quranRepeatFrom,
    to: s.quranRepeatTo,
    times: s.quranRepeatTimes,
    gapMs: s.quranRepeatGap * ListeningRules.msPerSecond,
  );

  static BoardSettingsReadModel withReciter(
    BoardSettingsReadModel s,
    String id,
    List<Passage>? passages,
    List<Passage> next,
  ) {
    if (passages == null) return s.copyWith(quranReciter: id);
    final Passage now = passages[s.quranPassage.clamp(0, passages.length - 1)];
    final int kept = next.indexWhere((Passage p) => p.spec == now.spec);
    final AyahRange first = now.ranges.first;
    return kept >= 0
        ? s.copyWith(quranReciter: id, quranPassage: kept)
        : s.copyWith(
            quranReciter: id,
            quranPassage: -1,
            quranSurah: first.surah,
            quranAyah: first.from,
          );
  }
}
