import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/inline_countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/passage_card.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_strip.dart';

/// "Ayet", upright: the verse and the hadith first, the times as a slim strip.
/// Without [hadith] the verse screen, without [verse] the hadith screen.
class UprightVerse extends StatelessWidget {
  const UprightVerse(
    this.b, {
    super.key,
    this.verse = true,
    this.hadith = true,
  });

  final Board b;
  final bool verse;
  final bool hadith;

  @override
  Widget build(BuildContext context) {
    final d = b.daily;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 20, 10, 16),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: DateBlock(b, size: 26)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Clock(b, size: 76),
                    const SizedBox(height: 4),
                    inlineCountdown(b, size: 22),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (d?.verse case final v? when verse)
                    Expanded(
                      child: PassageCard(
                        label: strings.verseOfDay,
                        passage: v,
                        textSize: 40,
                        card: false,
                      ),
                    ),
                  if (verse && hadith && d?.verse != null && d?.hadith != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Container(
                        height: 1,
                        color: AppPalette.white.withValues(alpha: .1),
                      ),
                    ),
                  if (d?.hadith case final h? when hadith)
                    Expanded(
                      child: PassageCard(
                        label: strings.hadithOfDay,
                        passage: h,
                        textSize: 40,
                        card: false,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          PrayerStrip(b, height: 170, gap: 6),
        ],
      ),
    );
  }
}
