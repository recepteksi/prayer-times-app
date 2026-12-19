import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_option_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/reading_speed_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/repeat_mode_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/quran/rules/listening_rules.dart';
import 'package:prayer_times_tv/domain/settings/enums/text_scale_enum.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_rules.dart';
import 'package:quran_sync/quran_sync.dart';

/// OK on a Kur'an menu row: moves its [QuranOptionEnum] one step, keeps it
/// and gives the player the new listening. Answers the settings now saved.
///
/// A range repeat (chosen in the repeat row, or [QuranOptionEnum.rangeHere])
/// starts at the ayah being read (the saved one when nothing plays) and takes
/// `ListeningRules.rangeExtra` more, within the surah or passage part being
/// read (its end when it is in that surah, else the surah's last ayah);
/// [QuranOptionEnum.rangeEnd] adds one ayah to it.
@injectable
final class CycleQuranOptionUseCase {
  const CycleQuranOptionUseCase(this._quran, this._settings);

  final QuranSessionInterface _quran;
  final SettingsRepositoryInterface _settings;

  BoardSettingsReadModel call(QuranOptionEnum option) {
    final BoardSettingsReadModel s = _settings.read();
    final BoardSettingsReadModel next = switch (option) {
      QuranOptionEnum.volume => s.copyWith(
        quranVolume: ListeningRules.nextVolume(s.quranVolume),
      ),
      QuranOptionEnum.speed => s.copyWith(
        quranSpeed: SettingsRules.cycle(
          ReadingSpeedEnum.values,
          s.quranSpeed,
          ValueConstants.one,
        ),
      ),
      QuranOptionEnum.repeat => _withMode(
        s,
        SettingsRules.cycle(
          RepeatModeEnum.values,
          s.quranRepeat,
          ValueConstants.one,
        ),
      ),
      QuranOptionEnum.repeatTimes => s.copyWith(
        quranRepeatTimes: SettingsRules.cycle(
          ListeningRules.repeatTimes,
          s.quranRepeatTimes,
          ValueConstants.one,
        ),
      ),
      QuranOptionEnum.repeatGap => s.copyWith(
        quranRepeatGap: SettingsRules.cycle(
          ListeningRules.repeatGaps,
          s.quranRepeatGap,
          ValueConstants.one,
        ),
      ),
      QuranOptionEnum.rangeEnd => s.copyWith(
        quranRepeatTo: ListeningRules.nextRangeEnd(
          s.quranRepeatFrom,
          s.quranRepeatTo,
          _lastAyah(s.quranRepeatSurah),
        ),
      ),
      QuranOptionEnum.rangeHere => _withMode(s, RepeatModeEnum.range),
      QuranOptionEnum.mealSize => s.copyWith(
        quranMealScale: SettingsRules.cycle(
          TextScaleEnum.values,
          s.quranMealScale,
          ValueConstants.one,
        ),
      ),
      QuranOptionEnum.arabicSize => s.copyWith(
        quranArabicScale: SettingsRules.cycle(
          TextScaleEnum.values,
          s.quranArabicScale,
          ValueConstants.one,
        ),
      ),
    };
    _settings.write(next);
    if (_quran.available) _quran.applyListening();
    return next;
  }

  BoardSettingsReadModel _withMode(
    BoardSettingsReadModel s,
    RepeatModeEnum mode,
  ) {
    if (mode != RepeatModeEnum.range || !_quran.available) {
      return s.copyWith(quranRepeat: mode);
    }
    final ReadingPosition? at = _quran.player.position.value;
    final int surah = at?.surah ?? s.quranSurah;
    final int last = _lastAyah(surah);
    final int from = (at?.ayah ?? s.quranAyah).clamp(ValueConstants.one, last);
    return s.copyWith(
      quranRepeat: mode,
      quranRepeatSurah: surah,
      quranRepeatFrom: from,
      quranRepeatTo: ListeningRules.newRangeEnd(from, last),
    );
  }

  int _lastAyah(int surah) {
    final AyahRange? now = _quran.available ? _quran.player.currentRange : null;
    if (now != null && now.surah == surah) return now.to;
    return _quran.available ? _quran.text.ayahCount(surah) : ValueConstants.one;
  }
}
