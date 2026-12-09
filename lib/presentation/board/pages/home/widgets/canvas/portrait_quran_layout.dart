import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/inline_countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/prayer_strip.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/quran_panel.dart';

/// The Quran on the upright 720×1280 canvas (a phone): the reader fills the
/// top; the clock, the countdown and the six times sit at the bottom.
List<Widget> portraitQuranLayout(Board b) => [
  Positioned(left: 28, right: 28, top: 24, bottom: 330, child: QuranPanel(b)),
  Positioned(
    left: 0,
    right: 0,
    bottom: 186,
    child: Column(
      children: [
        Clock(b, size: 72),
        const SizedBox(height: 4),
        inlineCountdown(b, size: 22, center: true),
      ],
    ),
  ),
  Positioned(
    left: 10,
    right: 10,
    bottom: 24,
    child: PrayerStrip(b, height: 140, gap: 6),
  ),
];
