import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_opacity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_radii.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/home_menu_items.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/menu_info.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/menu_picker.dart';

/// The panel over the darkened board: a picker (location, reading, first
/// ayah), or a menu — its title, a line about the data, the version or what
/// is read, the last action's message, and its rows in [columns] columns,
/// filled column by column. Each row holds its node of [nodes] (the page
/// moves the focus by hand). On an upright canvas ([portrait]) the panel is
/// narrower and the pickers have fewer columns. A menu with more rows than the
/// screen has room for is scaled down as a whole ([FittedBox]), so its last
/// rows are never off the screen; a picker pages its own list.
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
    BoardMenuEnum.reading ||
    BoardMenuEnum.ayah ||
    BoardMenuEnum.background => AppSizes.readingMenuWidth,
    BoardMenuEnum.readers || BoardMenuEnum.voices => AppSizes.quranMenuWidth,
    BoardMenuEnum.settings || BoardMenuEnum.quran => AppSizes.menuWidth,
  };

  @override
  Widget build(BuildContext context) {
    final Widget? picker = MenuPicker.of(state, cubit, portrait: portrait);
    final Widget panel = Container(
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
      child: picker ?? _rows(),
    );
    return Positioned.fill(
      child: ColoredBox(
        color: AppPalette.scrim,
        child: Center(
          child: picker == null
              ? FittedBox(fit: BoxFit.scaleDown, child: panel)
              : panel,
        ),
      ),
    );
  }

  Widget _rows() {
    final int perColumn =
        (items.rows.length + columns - ValueConstants.one) ~/ columns;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppText(
          MenuInfo.titleOf(state.menu),
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: AppSizes.textTitle,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.s),
        MenuInfo(state: state, quran: cubit.quran),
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
}
