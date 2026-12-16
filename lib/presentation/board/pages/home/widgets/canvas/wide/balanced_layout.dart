import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/passage_card.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_list.dart';

/// Times on the left as a list, today's verse and hadith as two cards.
List<Widget> balancedLayout(Board b) {
  final d = b.daily;
  return [
    Positioned(
      left: 20,
      top: 10,
      width: 500,
      bottom: 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DateBlock(b, size: 30),
          const SizedBox(height: 10),
          Clock(b, size: 112),
          const SizedBox(height: 10),
          Countdown(
            b,
            labelSize: 19,
            digitSize: 62,
            align: CrossAxisAlignment.start,
          ),
          const Spacer(),
          PrayerList(b, rowHeight: 56),
        ],
      ),
    ),
    if (d != null)
      Positioned(
        left: 540,
        right: 12,
        top: 12,
        bottom: 10,
        child: Column(
          children: [
            if (d.verse != null)
              Expanded(
                child: PassageCard(
                  label: strings.verseOfDay,
                  passage: d.verse!,
                  textSize: 36,
                ),
              ),
            if (d.verse != null && d.hadith != null) const SizedBox(height: 8),
            if (d.hadith != null)
              Expanded(
                child: PassageCard(
                  label: strings.hadithOfDay,
                  passage: d.hadith!,
                  textSize: 36,
                ),
              ),
          ],
        ),
      ),
  ];
}
