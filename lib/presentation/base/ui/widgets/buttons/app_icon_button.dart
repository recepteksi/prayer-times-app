import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';

/// A round icon button for touch (the phone layout's top icons and player
/// bar): [icon] at [size] in [color] (the ink by default), [tooltip] for
/// screen readers and long press. Not focusable: phones have no remote.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.size,
    super.key,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    child: IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: size),
      color: color ?? AppPalette.ink,
    ),
  );
}
