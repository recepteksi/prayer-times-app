import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/inline_countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/passage_card.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/prayer_strip.dart';

/// Verse and hadith first, large; times as a slim strip at the bottom.
List<Widget> verseLayout(Board b) {
  final d = b.daily;
  return [
    Positioned(
      left: 20,
      right: 20,
      top: 12,
      child: Row(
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
      ),
    ),
    if (d != null)
      Positioned(
        left: 20,
        right: 20,
        top: 168,
        bottom: 222,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (d.verse != null)
              Expanded(
                child: PassageCard(
                  label: strings.verseOfDay,
                  passage: d.verse!,
                  textSize: 44,
                  card: false,
                ),
              ),
            if (d.verse != null && d.hadith != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Container(
                  width: 1,
                  color: AppPalette.white.withValues(alpha: .1),
                ),
              ),
            if (d.hadith != null)
              Expanded(
                child: PassageCard(
                  label: strings.hadithOfDay,
                  passage: d.hadith!,
                  textSize: 44,
                  card: false,
                ),
              ),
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
}
