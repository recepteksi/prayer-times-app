import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/quran_panel.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_list.dart';

/// Quran in the large left part; clock, countdown and the six times at the side.
List<Widget> quranSideLayout(Board b) => [
  Positioned(left: 24, top: 14, right: 372, bottom: 14, child: QuranPanel(b)),
  Positioned(
    right: 367,
    top: 0,
    bottom: 0,
    child: Container(width: 1, color: AppPalette.hairline),
  ),
  Positioned(
    width: 330,
    right: 18,
    top: 12,
    bottom: 12,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DateBlock(b, size: 22),
        const SizedBox(height: 4),
        Clock(b, size: 84),
        const SizedBox(height: 6),
        Countdown(
          b,
          labelSize: 15,
          digitSize: 46,
          align: CrossAxisAlignment.start,
        ),
        const Spacer(),
        PrayerList(b, rowHeight: 50, fajrGap: 34),
      ],
    ),
  ),
];
