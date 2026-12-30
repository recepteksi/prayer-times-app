import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/background_picker.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/choice_picker.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/place/place_picker.dart';
import 'package:quran_sync/quran_sync.dart';

/// The picker of the open menu, shared by the TV panel and the phone sheet:
/// the location, the reading (passages and surahs), the first ayah or the
/// background photo; `null`
/// for an ordinary menu. `portrait` (an upright TV canvas) and `touch` (the
/// phone sheet) set the columns; `touch` also gives the pickers their sheet
/// header, whose ✕ closes the menu.
abstract final class MenuPicker {
  static const int _ayahColumns = 12;
  static const int _portraitAyahColumns = 6;
  static const int _touchAyahColumns = 5;
  static const int _portraitReadingColumns = 2;
  static const int _backgroundColumns = 4;
  static const int _portraitBackgroundColumns = 2;

  static Widget? of(
    HomeMenuState state,
    HomeCubit cubit, {
    bool portrait = false,
    bool touch = false,
  }) {
    final QuranSessionInterface? q = cubit.quran;
    final int? surah = state.ayahSurah;
    final VoidCallback? exit = touch ? cubit.closeMenu : null;
    if (state.menu == BoardMenuEnum.ayah && q != null && surah != null) {
      return ChoicePicker(
        key: ValueKey<String>('ayahs$surah'),
        title: strings.quranChooseAyah(q.surahName(surah)),
        sections: <(String, List<String>)>[
          (
            strings.quranAyahs,
            <String>[
              for (
                int a = ValueConstants.one;
                a <= q.text.surah(surah).ayahCount;
                a++
              )
                '$a',
            ],
          ),
        ],
        columns: touch
            ? _touchAyahColumns
            : portrait
            ? _portraitAyahColumns
            : _ayahColumns,
        initial: ValueConstants.zero,
        onPicked: (int a) => cubit.play.pickAyah(surah, a + ValueConstants.one),
        onClose: () => cubit.showMenu(BoardMenuEnum.reading),
        touch: touch,
        onExit: exit,
      );
    }
    if (state.menu == BoardMenuEnum.reading && q != null) {
      return ChoicePicker(
        key: const ValueKey<String>('reading'),
        title: strings.quranChoose,
        sections: <(String, List<String>)>[
          (
            strings.quranPassages,
            <String>[for (final Passage p in q.passages) q.passageLabel(p)],
          ),
          (
            strings.quranSurahs,
            <String>[
              for (final SurahInfo s in q.text.surahs)
                '${s.number}. ${s.name(q.lang)}',
            ],
          ),
        ],
        columns: touch
            ? ValueConstants.one
            : portrait
            ? _portraitReadingColumns
            : ChoicePicker.defaultColumns,
        emptyNote: strings.quranNoPassages(
          q.reciter?.name(q.lang) ?? CharConstants.empty,
        ),
        initial: q.pickerIndex,
        onPicked: cubit.play.pickReading,
        onClose: () => cubit.showMenu(BoardMenuEnum.quran),
        touch: touch,
        onExit: exit,
      );
    }
    if (state.menu == BoardMenuEnum.background) {
      return BackgroundPicker(
        cubit: cubit,
        language: state.board.settings.language,
        columns: touch || portrait
            ? _portraitBackgroundColumns
            : _backgroundColumns,
        touch: touch,
        onExit: exit,
      );
    }
    if (state.menu == BoardMenuEnum.place) {
      return PlacePicker(
        countries: cubit.times.countries,
        provinces: cubit.times.provinces,
        districts: cubit.times.districts,
        current: state.board.place,
        onPicked: cubit.times.changePlace,
        onClose: () => cubit.showMenu(BoardMenuEnum.settings),
        touch: touch,
        onExit: exit,
      );
    }
    return null;
  }
}
