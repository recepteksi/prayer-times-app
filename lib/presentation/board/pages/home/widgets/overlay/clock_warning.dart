import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// Shown while the TV's clock was never set (a year before the board
/// existed): the times would be wrong.
class ClockWarning extends StatelessWidget {
  const ClockWarning({super.key});

  static const double _top = 400;

  @override
  Widget build(BuildContext context) => Positioned(
    left: ValueConstants.zeroDouble,
    right: ValueConstants.zeroDouble,
    top: _top,
    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.panel,
          vertical: AppSpacing.l,
        ),
        decoration: BoxDecoration(
          color: AppPalette.warning,
          borderRadius: BorderRadius.circular(AppSpacing.l),
        ),
        child: AppText(
          strings.clockWrong,
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: AppSizes.textNotice,
          ),
        ),
      ),
    ),
  );
}
