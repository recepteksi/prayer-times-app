import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_opacity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_radii.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// The control bar's labelled mode switch: "Kur'an" on a times screen,
/// "Vakitler" on a Quran screen ([quranMode]).
class ModeButton extends StatelessWidget {
  const ModeButton({required this.quranMode, required this.onTap, super.key});

  final bool quranMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.xs),
    child: InkWell(
      onTap: onTap,
      canRequestFocus: false,
      borderRadius: BorderRadius.circular(AppRadii.mode),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxxl,
          vertical: AppSpacing.m,
        ),
        decoration: BoxDecoration(
          color: AppPalette.accent.withValues(alpha: AppOpacity.modeFill),
          borderRadius: BorderRadius.circular(AppRadii.mode),
          border: Border.all(
            color: AppPalette.accent.withValues(alpha: AppOpacity.modeBorder),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              quranMode ? Icons.schedule : Icons.menu_book,
              color: AppPalette.accent,
              size: AppSizes.iconMode,
            ),
            const SizedBox(width: AppSpacing.m),
            AppText(
              quranMode ? strings.barModeTimes : strings.barModeQuran,
              style: TextStyle(
                color: AppPalette.accent,
                fontSize: AppSizes.textMode,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
