import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/prayer_list.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/quran_panel.dart';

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
        PrayerList(b, rowHeight: 50),
      ],
    ),
  ),
];
