import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_opacity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/bar_button.dart';

/// Bottom-right, faint: brings up the control bar on computers and the web.
class CornerButton extends StatelessWidget {
  const CornerButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Positioned(
    right: AppSpacing.xl,
    bottom: AppSpacing.xl,
    child: Opacity(
      opacity: AppOpacity.corner,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.tinted(AppPalette.cornerGlass),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppPalette.white.withValues(alpha: AppOpacity.barBorder),
          ),
        ),
        child: BarButton(Icons.tune, strings.barShowControls, onTap),
      ),
    ),
  );
}
