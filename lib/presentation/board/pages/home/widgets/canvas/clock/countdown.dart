import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/string_lists.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';

/// Label ("AKŞAM VAKTİNE") and the live countdown to the next prayer.
/// For `ScheduleRules.enteredMinutes` after a prayer time the label says it has started.
class Countdown extends StatelessWidget {
  const Countdown(
    this.board, {
    super.key,
    required this.labelSize,
    required this.digitSize,
    this.align = CrossAxisAlignment.center,
  });

  final Board board;
  final double labelSize;
  final double digitSize;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    final s = board;
    final entered = s.justEntered != null;
    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppText(
          entered
              ? strings.prayerStarted(strings.upper(s.justEntered!))
              : strings.untilPrayer(strings.upper(s.nextName)),
          style: TextStyle(
            color: entered ? AppPalette.accent : AppPalette.muted,
            fontSize: labelSize,
            letterSpacing: labelSize * .28,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: labelSize * .2),
        RepaintBoundary(
          child: ValueListenableBuilder<DateTime>(
            valueListenable: board.clock,
            builder: (_, now, _) {
              var left = s.next.difference(now);
              if (left.isNegative) left = Duration.zero;
              final h = left.inHours,
                  m = left.inMinutes % 60,
                  sec = left.inSeconds % 60;
              return AppText(
                entered
                    ? strings.timeToNext(s.nextName, h, m)
                    : '${DateCopy.two(h)}:${DateCopy.two(m)}:${DateCopy.two(sec)}',
                style: TextStyle(
                  color: AppPalette.ink,
                  fontSize: entered ? digitSize * .45 : digitSize,
                  fontWeight: FontWeight.w200,
                  height: 1.1,
                  fontFeatures: AppPalette.tabular,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
