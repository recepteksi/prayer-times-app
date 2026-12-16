import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/inline_countdown.dart';

/// Top band of "Vakitler ve ayet": place and date on the left, the large
/// clock with the countdown under it on the right. The Quran band screen uses
/// the same band so the clock never moves when the mode changes.
class BoardHeader extends StatelessWidget {
  const BoardHeader(this.b, {super.key});

  final Board b;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: DateBlock(b, size: 34)),
      Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Clock(b, size: 98),
          const SizedBox(height: 6),
          inlineCountdown(b, size: 28),
        ],
      ),
    ],
  );
}
