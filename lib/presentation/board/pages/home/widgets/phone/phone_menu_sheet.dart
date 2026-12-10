import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_opacity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_radii.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/home_menu_items.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/menu_info.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/menu_picker.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_sheet_header.dart';

/// Phones and tablets: the open menu or picker as a bottom sheet over the
/// darkened board, at the screen's own size (not inside the scaled board
/// canvas, so rows are real 48 dp finger targets). A tap outside it or a
/// swipe down closes the menu; ← ([onBack], sub-menus only) goes one level
/// up, ✕ closes. On a tablet it stays phone-wide, centred. Same rows as the
/// TV panel ([items]) and the same pickers ([MenuPicker]).
class PhoneMenuSheet extends StatelessWidget {
  const PhoneMenuSheet({
    required this.state,
    required this.cubit,
    required this.items,
    super.key,
    this.onBack,
  });

  static const double _maxWidth = 640;
  static const double _maxHeight = .88;
  static const double _handleWidth = 36;
  static const double _handleHeight = 4;
  static const double _closeSpeed = 600;
  static const double _rowGap = 6;
  static const String _uiFont = 'Roboto';

  final HomeMenuState state;
  final HomeCubit cubit;
  final HomeMenuItems items;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets insets = MediaQuery.viewPaddingOf(context);
    final double height = MediaQuery.sizeOf(context).height - insets.top;
    final Widget? picker = MenuPicker.of(state, cubit, touch: true);
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: cubit.closeMenu,
            child: const ColoredBox(color: AppPalette.scrim),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: _maxWidth,
              maxHeight: height * _maxHeight,
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragEnd: (DragEndDetails d) {
                if ((d.primaryVelocity ?? ValueConstants.zeroDouble) >
                    _closeSpeed) {
                  cubit.closeMenu();
                }
              },
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppPalette.tinted(AppPalette.panel),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadii.panel),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: AppPalette.white.withValues(
                        alpha: AppOpacity.panelBorder,
                      ),
                    ),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s,
                    AppSpacing.s,
                    AppSpacing.s,
                    insets.bottom + AppSpacing.l,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Center(
                        child: Container(
                          width: _handleWidth,
                          height: _handleHeight,
                          decoration: BoxDecoration(
                            color: AppPalette.muted,
                            borderRadius: BorderRadius.circular(AppRadii.s),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (picker != null)
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s,
                            ),
                            child: picker,
                          ),
                        )
                      else ...<Widget>[
                        PhoneSheetHeader(
                          title: MenuInfo.titleOf(state.menu),
                          onBack: onBack,
                          onClose: cubit.closeMenu,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.l,
                          ),
                          child: MenuInfo(state: state, quran: cubit.quran),
                        ),
                        const SizedBox(height: AppSpacing.l),
                        Flexible(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                for (final (String label, VoidCallback action)
                                    in items.rows)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: _rowGap,
                                    ),
                                    child: AppButton(
                                      label: label,
                                      onPressed: action,
                                      size: AppButtonSizeEnum.touch,
                                      fontFamily: _uiFont,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
