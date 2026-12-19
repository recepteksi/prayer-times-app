import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// A column's heading in the slideshow editor, or a [quiet] note under it.
class SlideLabel extends StatelessWidget {
  const SlideLabel(this.text, {super.key, this.quiet = false});

  final String text;
  final bool quiet;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s),
    child: AppText(
      text,
      style: TextStyle(
        color: quiet ? AppPalette.muted : AppPalette.accent,
        fontSize: quiet ? AppSizes.textBody : AppSizes.textButton,
        fontWeight: quiet ? FontWeight.w400 : FontWeight.w600,
      ),
    ),
  );
}
