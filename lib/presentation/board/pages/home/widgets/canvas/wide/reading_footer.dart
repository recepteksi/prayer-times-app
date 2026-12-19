import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/inline_countdown.dart';

/// The slim bottom line of the reading screens (verse, hadith,
/// announcement): place and date on the left, the countdown to the next
/// prayer and the clock on the right, over a hairline. The times screens
/// have no such line, so a slideshow visibly changes the whole screen.
class ReadingFooter extends StatelessWidget {
  const ReadingFooter(this.b, {super.key});

  final Board b;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(height: 1, color: AppPalette.white.withValues(alpha: .1)),
      const SizedBox(height: 14),
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: DateBlock(b, size: 22)),
          inlineCountdown(b, size: 24),
          const SizedBox(width: 28),
          Clock(b, size: 56),
        ],
      ),
    ],
  );
}
