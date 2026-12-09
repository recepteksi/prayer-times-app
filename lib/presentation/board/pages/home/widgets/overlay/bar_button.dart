import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';

/// A round button of the mouse / touch control bar. Not focusable: the
/// remote's focus stays on the board and the menus. [big] is the play /
/// pause button.
class BarButton extends StatelessWidget {
  const BarButton(
    this.icon,
    this.tooltip,
    this.onTap, {
    super.key,
    this.big = false,
  });

  static const double _radius = 28;
  static const double _bigRadius = 34;

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool big;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkResponse(
      onTap: onTap,
      canRequestFocus: false,
      radius: big ? _bigRadius : _radius,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Icon(
          icon,
          size: big ? AppSizes.iconBarBig : AppSizes.iconBar,
          color: big ? AppPalette.accent : AppPalette.ink,
        ),
      ),
    ),
  );
}
