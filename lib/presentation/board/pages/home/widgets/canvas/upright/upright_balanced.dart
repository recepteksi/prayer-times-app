import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/passage_card.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_list.dart';

/// "Dengeli", upright: the times as a list, the verse and the hadith as cards.
class UprightBalanced extends StatelessWidget {
  const UprightBalanced(this.b, {super.key});

  final Board b;

  @override
  Widget build(BuildContext context) {
    final d = b.daily;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: DateBlock(b, size: 28)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Clock(b, size: 92),
                    const SizedBox(height: 6),
                    Countdown(
                      b,
                      labelSize: 15,
                      digitSize: 46,
                      align: CrossAxisAlignment.end,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PrayerList(b, rowHeight: 62),
          if (d?.verse case final verse?) ...[
            const SizedBox(height: 10),
            Expanded(
              child: PassageCard(
                label: strings.verseOfDay,
                passage: verse,
                textSize: 34,
              ),
            ),
          ],
          if (d?.hadith case final hadith?) ...[
            const SizedBox(height: 10),
            Expanded(
              child: PassageCard(
                label: strings.hadithOfDay,
                passage: hadith,
                textSize: 34,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
