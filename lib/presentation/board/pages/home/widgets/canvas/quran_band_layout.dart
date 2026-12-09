import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/inline_countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/prayer_strip.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/quran_panel.dart';

/// Quran across the whole width; the times as a slim band at the bottom.
List<Widget> quranBandLayout(Board b) => [
  Positioned(left: 40, right: 40, top: 14, bottom: 168, child: QuranPanel(b)),
  Positioned(
    left: 10,
    right: 10,
    bottom: 10,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Clock(b, size: 62),
              const SizedBox(height: 4),
              inlineCountdown(b, size: 17),
            ],
          ),
        ),
        Expanded(child: PrayerStrip(b, height: 140, gap: 8)),
      ],
    ),
  ),
];
