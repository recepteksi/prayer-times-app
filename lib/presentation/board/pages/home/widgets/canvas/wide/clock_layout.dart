import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/inline_countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_strip.dart';

/// A large clock for reading across the hall; times below the horizon.
List<Widget> clockLayout(Board b) => [
  Positioned(
    left: 0,
    right: 0,
    top: 12,
    child: DateBlock(b, size: 38, align: CrossAxisAlignment.center),
  ),
  Positioned(
    left: 0,
    right: 0,
    top: 132,
    child: Center(child: Clock(b, size: 250, weight: FontWeight.w200)),
  ),
  Positioned(
    left: 0,
    right: 0,
    top: 392,
    child: inlineCountdown(b, size: 44, center: true),
  ),
  Positioned(
    left: 10,
    right: 10,
    top: 528,
    child: PrayerStrip(b, height: 182, gap: 8),
  ),
];
