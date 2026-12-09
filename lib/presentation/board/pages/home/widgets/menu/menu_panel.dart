import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_opacity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_radii.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/board_message_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/quran_title_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/choice_picker.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/home_menu_items.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/place_picker.dart';
import 'package:quran_sync/quran_sync.dart';

/// The panel over the darkened board: a picker (location, reading, first
/// ayah), or a menu — its title, a line about the data, the version or what
/// is read, the last action's message, and its rows in [columns] columns,
/// filled column by column. Each row holds its node of [nodes] (the page
/// moves the focus by hand). On an upright canvas ([portrait]) the panel is
/// narrower and the pickers have fewer columns.
class MenuPanel extends StatelessWidget {
  const MenuPanel({
    required this.state,
    required this.cubit,
    required this.items,
    required this.nodes,
    required this.columns,
    this.portrait = false,
    super.key,
  });

  static const int _ayahColumns = 12;
  static const int _portraitAyahColumns = 6;
  static const int _portraitReadingColumns = 2;
  static const double _rowGap = 5;
  static const String _uiFont = 'Roboto';

  final HomeMenuState state;
  final HomeCubit cubit;
  final HomeMenuItems items;
  final List<FocusNode> nodes;
  final int columns;
  final bool portrait;

  double get _width {
    final double w = _landscapeWidth;
    return portrait && w > AppSizes.portraitMenuWidth
        ? AppSizes.portraitMenuWidth
        : w;
  }

  double get _landscapeWidth => switch (state.menu) {
    BoardMenuEnum.place => AppSizes.placeMenuWidth,
    BoardMenuEnum.reading || BoardMenuEnum.ayah => AppSizes.readingMenuWidth,
    BoardMenuEnum.quran ||
    BoardMenuEnum.readers ||
    BoardMenuEnum.voices => AppSizes.quranMenuWidth,
    BoardMenuEnum.settings => AppSizes.menuWidth,
  };

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: ColoredBox(
      color: AppPalette.scrim,
      child: Center(
        child: Container(
          width: _width,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.panelSide,
            vertical: AppSpacing.panelTop,
          ),
          decoration: BoxDecoration(
            color: AppPalette.tinted(AppPalette.panel),
            borderRadius: BorderRadius.circular(AppRadii.panel),
            border: Border.all(
              color: AppPalette.white.withValues(alpha: AppOpacity.panelBorder),
            ),
          ),
          child: _content(),
        ),
      ),
    ),
  );

  Widget _content() {
    final QuranSessionInterface? q = cubit.quran;
    final int? surah = state.ayahSurah;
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
        columns: portrait ? _portraitAyahColumns : _ayahColumns,
        initial: ValueConstants.zero,
        onPicked: (int a) => cubit.pickAyah(surah, a + ValueConstants.one),
        onClose: () => cubit.showMenu(BoardMenuEnum.reading),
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
        columns: portrait
            ? _portraitReadingColumns
            : ChoicePicker.defaultColumns,
        emptyNote: strings.quranNoPassages(
          q.reciter?.name(q.lang) ?? CharConstants.empty,
        ),
        initial: q.pickerIndex,
        onPicked: cubit.pickReading,
        onClose: () => cubit.showMenu(BoardMenuEnum.quran),
      );
    }
    if (state.menu == BoardMenuEnum.place) {
      return PlacePicker(
        provinces: cubit.provinces,
        districts: cubit.districts,
        current: state.board.place,
        onPicked: cubit.changePlace,
        onClose: () => cubit.showMenu(BoardMenuEnum.settings),
      );
    }
    final int perColumn =
        (items.rows.length + columns - ValueConstants.one) ~/ columns;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppText(
          switch (state.menu) {
            BoardMenuEnum.readers => strings.quranReadersTitle,
            BoardMenuEnum.voices => strings.quranVoicesTitle,
            BoardMenuEnum.quran => strings.quranMenuTitle,
            _ => strings.settings,
          },
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: AppSizes.textTitle,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.s),
        ..._lines(q),
        if (state.message case final m?) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          AppText(
            boardMessageCopy(m),
            style: TextStyle(
              color: AppPalette.accent,
              fontSize: AppSizes.textBody,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xxxl),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (
              int col = ValueConstants.zero;
              col < columns;
              col++
            ) ...<Widget>[
              if (col > ValueConstants.zeroDouble)
                const SizedBox(width: AppSpacing.xxl),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final (int i, (String label, VoidCallback action))
                        in items.rows.indexed)
                      if (i ~/ perColumn == col)
                        Padding(
                          padding: const EdgeInsets.only(bottom: _rowGap),
                          child: AppButton(
                            label: label,
                            focusNode: nodes[i],
                            onPressed: action,
                            fontFamily: _uiFont,
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  List<Widget> _lines(QuranSessionInterface? q) {
    const TextStyle first = TextStyle(
      color: AppPalette.muted,
      fontSize: AppSizes.textBody,
    );
    final TextStyle second = TextStyle(
      color: AppPalette.muted.withValues(alpha: AppOpacity.credit),
      fontSize: AppSizes.textSmall,
    );
    final String reciter =
        q?.playingReciter?.name(q.lang) ?? CharConstants.empty;
    return switch (state.menu) {
      BoardMenuEnum.voices when q != null => <Widget>[
        AppText(strings.voicesHint(reciter), style: first),
      ],
      BoardMenuEnum.quran || BoardMenuEnum.readers when q != null => <Widget>[
        AppText(
          <String>[
            quranTitleCopy(q.titleOf(q.player.rangeIndex.value)),
            reciter,
          ].where((String t) => t.isNotEmpty).join('  ·  '),
          style: first,
        ),
        const SizedBox(height: AppSpacing.xxs),
        AppText(strings.quranCredit, style: second),
      ],
      _ => <Widget>[
        AppText(switch (state.board.lastOfficialDate) {
          final DateTime last => strings.officialDataUntil(DateCopy.long(last)),
          null => strings.noOfficialData,
        }, style: first),
        const SizedBox(height: AppSpacing.xxs),
        AppText(
          state.board.device.version.isEmpty
              ? strings.source
              : '${strings.source}  ·  ${strings.appVersion(state.board.device.version)}',
          style: second,
        ),
      ],
    };
  }
}
