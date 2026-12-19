import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// The board during the night rest: a black screen with one dim line saying
/// when the board comes back and that any key brings it back now. Nothing on
/// it changes, so the TV draws nothing until the rest ends.
class NightRestView extends StatelessWidget {
  const NightRestView({required this.wake, super.key});

  static const int _minutesPerHour = 60;

  final DateTime wake;

  @override
  Widget build(BuildContext context) => Material(
    color: AppPalette.black,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.panel),
        child: AppText(
          strings.nightRestScreen(
            DateCopy.hhmm(wake.hour * _minutesPerHour + wake.minute),
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppPalette.muted,
            fontSize: AppSizes.textTitle,
          ),
        ),
      ),
    ),
  );
}
