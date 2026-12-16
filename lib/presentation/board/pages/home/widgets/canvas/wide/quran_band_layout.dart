import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/quran_panel.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_strip.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/board_header.dart';

/// Laid out exactly like "Vakitler ve ayet": the same header (date left,
/// large clock and countdown right) and the same full-width times strip, so
/// switching modes moves nothing; the Quran takes the verse/hadith area.
List<Widget> quranBandLayout(Board b) => [
  Positioned(left: 20, right: 20, top: 12, child: BoardHeader(b)),
  Positioned(left: 40, right: 40, top: 168, bottom: 222, child: QuranPanel(b)),
  Positioned(
    left: 10,
    right: 10,
    bottom: 10,
    child: PrayerStrip(b, height: 176, gap: 8),
  ),
];
