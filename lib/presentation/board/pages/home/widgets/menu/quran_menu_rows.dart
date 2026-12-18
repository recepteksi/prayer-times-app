import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_control_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_option_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/reading_speed_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/repeat_mode_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/quran/rules/listening_rules.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/quran_title_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/touch_wording.dart';

/// The Kur'an menu's rows, each a label and what OK does: back to the times,
/// playback, what is read and by whom, then the listening as in the Quran
/// app's "Dinleme" sheet (volume, speed, repeat; how many times once
/// something repeats, the silence before an ayah or range repeat, and the
/// range's end and a new start for a range), the text sizes and the settings.
/// Every listening row moves its choice one step and wraps round (a remote
/// has only OK). [readingRow] is where the focus goes back to when the
/// reading picker closes.
final class QuranMenuRows {
  QuranMenuRows(this.state, this.cubit, this.q) {
    rows = _rows();
  }

  final HomeMenuState state;
  final HomeCubit cubit;
  final QuranSessionInterface q;
  late final List<(String, VoidCallback)> rows;
  int readingRow = ValueConstants.zero;

  BoardSettingsReadModel get _s => state.board.settings;

  void _leaveThen(VoidCallback then) {
    cubit.closeMenu();
    then();
  }

  (String, VoidCallback) _option(String label, QuranOptionEnum option) =>
      (label, () => cubit.cycleQuranOption(option));

  List<(String, VoidCallback)> _rows() {
    final List<(String, VoidCallback)> items = <(String, VoidCallback)>[
      (strings.modeToTimes, () => _leaveThen(cubit.switchMode)),
      if (q.player.isActive) ...<(String, VoidCallback)>[
        (
          q.player.userPaused.value
              ? (TouchWording.on
                    ? strings.quranResumeTouch
                    : strings.quranResume)
              : (TouchWording.on
                    ? strings.quranPauseTouch
                    : strings.quranPause),
          () => _leaveThen(
            () => cubit.controlQuran(QuranControlEnum.togglePause),
          ),
        ),
        (
          strings.quranRestart,
          () => _leaveThen(() => cubit.controlQuran(QuranControlEnum.restart)),
        ),
      ],
      if (q.catalog.reciters.isNotEmpty)
        (
          strings.quranReciter(
            q.playingReciter?.name(q.lang) ?? CharConstants.empty,
          ),
          () => cubit.showMenu(BoardMenuEnum.readers),
        ),
    ];
    readingRow = items.length;
    final RepeatModeEnum mode = _s.quranRepeat;
    items.addAll(<(String, VoidCallback)>[
      (
        strings.quranReading(quranTitleCopy(q.readingTitle)),
        () => cubit.showMenu(BoardMenuEnum.reading),
      ),
      (strings.quranVoices, () => cubit.showMenu(BoardMenuEnum.voices)),
      _option(
        strings.quranVolume(ListeningRules.volumePercent(_s.quranVolume)),
        QuranOptionEnum.volume,
      ),
      _option(strings.quranSpeed(_speed(_s.quranSpeed)), QuranOptionEnum.speed),
      _option(strings.quranRepeat(_repeat(mode)), QuranOptionEnum.repeat),
      if (mode != RepeatModeEnum.off)
        _option(
          strings.quranRepeatTimes(
            _s.quranRepeatTimes == ListeningRules.endless
                ? strings.repeatEndless
                : strings.repeatTimesValue(_s.quranRepeatTimes),
          ),
          QuranOptionEnum.repeatTimes,
        ),
      if (mode == RepeatModeEnum.ayah || mode == RepeatModeEnum.range)
        _option(
          strings.quranRepeatGap(
            _s.quranRepeatGap == ListeningRules.noGap
                ? strings.repeatGapNone
                : strings.repeatGapValue(_s.quranRepeatGap),
          ),
          QuranOptionEnum.repeatGap,
        ),
      if (mode == RepeatModeEnum.range) ...<(String, VoidCallback)>[
        _option(
          strings.quranRangeEnd(_s.quranRepeatTo),
          QuranOptionEnum.rangeEnd,
        ),
        _option(strings.quranRangeHere, QuranOptionEnum.rangeHere),
      ],
      _option(
        strings.quranMealSize(_s.quranMealScale.percent),
        QuranOptionEnum.mealSize,
      ),
      _option(
        strings.quranArabicSize(_s.quranArabicScale.percent),
        QuranOptionEnum.arabicSize,
      ),
      (strings.openSettings, () => cubit.showMenu(BoardMenuEnum.settings)),
      if (!TouchWording.on) (strings.close, cubit.closeMenu),
    ]);
    return items;
  }

  String _repeat(RepeatModeEnum mode) => switch (mode) {
    RepeatModeEnum.off => strings.repeatOff,
    RepeatModeEnum.ayah => strings.repeatAyah,
    RepeatModeEnum.range => strings.repeatRange(
      _s.quranRepeatFrom,
      _s.quranRepeatTo,
    ),
    RepeatModeEnum.all => strings.repeatAll,
  };

  static String _speed(ReadingSpeedEnum speed) => switch (speed) {
    ReadingSpeedEnum.half => strings.speedHalf,
    ReadingSpeedEnum.slow => strings.speedSlow,
    ReadingSpeedEnum.normal => strings.speedNormal,
    ReadingSpeedEnum.brisk => strings.speedBrisk,
    ReadingSpeedEnum.fast => strings.speedFast,
    ReadingSpeedEnum.twice => strings.speedTwice,
  };
}
