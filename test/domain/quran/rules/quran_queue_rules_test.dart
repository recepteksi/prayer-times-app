import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/quran/enums/repeat_mode_enum.dart';
import 'package:prayer_times_tv/domain/quran/rules/quran_queue_rules.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:quran_sync/quran_sync.dart';

Passage _p(String spec) => Passage.parse(spec, (_) => 286);

void main() {
  final List<Passage> mine = <Passage>[_p('2:1-5'), _p('18:1-10')];
  final BoardSettingsReadModel s = BoardSettingsReadModel.defaults.copyWith(
    quranReciter: 'old',
    quranPassage: 1,
  );

  test('a new reciter with the same passage keeps it', () {
    final BoardSettingsReadModel next = QuranQueueRules.withReciter(
      s,
      'new',
      mine,
      <Passage>[_p('18:1-10')],
    );
    expect(next.quranReciter, 'new');
    expect(next.quranPassage, 0);
  });

  test('a new reciter without the passage reads the whole Quran from it', () {
    final BoardSettingsReadModel next = QuranQueueRules.withReciter(
      s,
      'new',
      mine,
      <Passage>[_p('2:1-5')],
    );
    expect(next.quranPassage, -1);
    expect((next.quranSurah, next.quranAyah), (18, 1));
  });

  test('reading the whole Quran only changes the reciter', () {
    expect(
      QuranQueueRules.withReciter(s, 'new', null, mine),
      s.copyWith(quranReciter: 'new'),
    );
  });

  test('an ayah inside the repeat range is in range', () {
    final BoardSettingsReadModel r = s.copyWith(
      quranRepeat: RepeatModeEnum.range,
      quranRepeatSurah: 2,
      quranRepeatFrom: 3,
      quranRepeatTo: 6,
    );
    expect(QuranQueueRules.inRange(r, 2, 4), isTrue);
    expect(QuranQueueRules.inRange(r, 2, 7), isFalse);
    expect(QuranQueueRules.inRange(r, 3, 4), isFalse);
    expect(QuranQueueRules.repeatOf(r).mode, QuranRepeatMode.range);
  });
}
