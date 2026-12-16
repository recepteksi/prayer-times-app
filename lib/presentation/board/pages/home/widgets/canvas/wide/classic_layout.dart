import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_strip.dart';

/// Times first: big countdown and six large tiles over the mosque horizon.
List<Widget> classicLayout(Board b) => [
  Positioned(
    left: 20,
    right: 20,
    top: 14,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: DateBlock(b, size: 44)),
        Clock(b, size: 164),
      ],
    ),
  ),
  Positioned(
    left: 0,
    right: 0,
    top: 186,
    child: Countdown(b, labelSize: 32, digitSize: 142),
  ),
  Positioned(
    left: 10,
    right: 10,
    top: 488,
    child: PrayerStrip(b, height: 222, gap: 8),
  ),
];
