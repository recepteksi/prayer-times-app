import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/inline_countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/passage_card.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/times_row.dart';

/// Calm and centred: clock, countdown, the prayer (dua) of the day, times as text.
List<Widget> simpleLayout(Board b) {
  final dua = b.daily?.prayer;
  return [
    Positioned(
      left: 0,
      right: 0,
      top: 12,
      child: DateBlock(b, size: 32, align: CrossAxisAlignment.center),
    ),
    Positioned(
      left: 0,
      right: 0,
      top: 118,
      child: Center(child: Clock(b, size: 150, weight: FontWeight.w200)),
    ),
    Positioned(
      left: 0,
      right: 0,
      top: 282,
      child: inlineCountdown(b, size: 32, center: true),
    ),
    if (dua != null)
      Positioned(
        left: 24,
        right: 24,
        top: 338,
        height: 206,
        child: PassageCard(
          label: strings.prayerOfDay,
          passage: dua,
          textSize: 33,
          card: false,
        ),
      ),
    Positioned(left: 8, right: 8, bottom: 8, height: 140, child: TimesRow(b)),
  ];
}
