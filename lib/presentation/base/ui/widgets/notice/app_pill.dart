import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_opacity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_radii.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// A small rounded notice in the accent colour: the corner notice asking for
/// Wi-Fi, or the design's name after a design change ([solid] on a dark glass so it reads
/// over any design). Never a pop-up over the times.
class AppPill extends StatelessWidget {
  const AppPill({
    required this.icon,
    required this.text,
    super.key,
    this.solid = false,
  });

  static const double _letterSpacing = .3;

  final IconData icon;
  final String text;
  final bool solid;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.xl,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: solid
          ? AppPalette.tinted(AppPalette.glass)
          : AppPalette.accent.withValues(alpha: AppOpacity.pillFill),
      borderRadius: BorderRadius.circular(AppRadii.pill),
      border: Border.all(
        color: AppPalette.accent.withValues(alpha: AppOpacity.pillBorder),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, color: AppPalette.accent, size: AppSizes.iconPill),
        const SizedBox(width: AppSpacing.s),
        AppText(
          text,
          style: TextStyle(
            color: AppPalette.accent,
            fontSize: AppSizes.textSmall,
            letterSpacing: _letterSpacing,
          ),
        ),
      ],
    ),
  );
}
