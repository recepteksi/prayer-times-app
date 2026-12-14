import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/inline_countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/prayer_strip.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/quran_panel.dart';

/// Quran across the whole width; the times at the bottom as large as on
/// "Vakitler ve ayet" (same full-width strip, so switching screens keeps
/// their size), the clock and countdown on one line just above them, right.
List<Widget> quranBandLayout(Board b) => [
  Positioned(left: 40, right: 40, top: 14, bottom: 254, child: QuranPanel(b)),
  Positioned(
    right: 16,
    bottom: 198,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        inlineCountdown(b, size: 20),
        const SizedBox(width: 24),
        Clock(b, size: 50),
      ],
    ),
  ),
  Positioned(
    left: 10,
    right: 10,
    bottom: 10,
    child: PrayerStrip(b, height: 176, gap: 8),
  ),
];
