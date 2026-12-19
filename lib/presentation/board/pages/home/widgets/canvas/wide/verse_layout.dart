import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/passage_card.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_strip.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/board_header.dart';

/// Verse and hadith first, large; times as a slim strip at the bottom.
/// Without [hadith] it is the verse screen, without [verse] the hadith
/// screen: one text, the whole width.
List<Widget> verseLayout(Board b, {bool verse = true, bool hadith = true}) {
  final d = b.daily;
  return [
    Positioned(left: 20, right: 20, top: 12, child: BoardHeader(b)),
    if (d != null)
      Positioned(
        left: 20,
        right: 20,
        top: 168,
        bottom: 222,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (verse && d.verse != null)
              Expanded(
                child: PassageCard(
                  label: strings.verseOfDay,
                  passage: d.verse!,
                  textSize: 44,
                  card: false,
                ),
              ),
            if (verse && hadith && d.verse != null && d.hadith != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Container(
                  width: 1,
                  color: AppPalette.white.withValues(alpha: .1),
                ),
              ),
            if (hadith && d.hadith != null)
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
