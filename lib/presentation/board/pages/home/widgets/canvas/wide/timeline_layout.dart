import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/day_line.dart';

/// The day as a line: six points, the part already lived in the AppPalette.accent.
List<Widget> timelineLayout(Board b) => [
  Positioned(
    left: 20,
    right: 20,
    top: 14,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: DateBlock(b, size: 40)),
        Clock(b, size: 146),
      ],
    ),
  ),
  Positioned(
    left: 0,
    right: 0,
    top: 180,
    child: Countdown(b, labelSize: 30, digitSize: 132),
  ),
  Positioned(left: 8, right: 8, top: 450, height: 240, child: DayLine(b)),
];
