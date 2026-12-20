import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// What the camera screen shows when the camera cannot start: allow the
/// camera, or go back and paste the TV's code.
class ScanError extends StatelessWidget {
  const ScanError({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppPalette.background,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.panel),
        child: AppText(
          strings.tvsNoCamera,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: AppSizes.textBody,
          ),
        ),
      ),
    ),
  );
}
