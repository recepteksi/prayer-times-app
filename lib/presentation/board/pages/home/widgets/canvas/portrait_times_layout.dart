import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_passage_read_model.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/inline_countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/passage_card.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/prayer_list.dart';

/// A times design on the upright 720×1280 canvas (a phone): date, a large
/// clock, the countdown and the six times in a list; below them the text of
/// the day — verse and hadith ("Ayet ve hadis"), the prayer ("Sade ve dua"),
/// else the verse.
List<Widget> portraitTimesLayout(ScreenDesignEnum design, Board b) {
  final d = b.daily;
  final cards = <(String, DailyPassageReadModel)>[
    if (design == ScreenDesignEnum.simple) ...[
      if (d?.prayer case final p?) (strings.prayerOfDay, p),
    ] else ...[
      if (d?.verse case final v?) (strings.verseOfDay, v),
      if (design == ScreenDesignEnum.verse)
        if (d?.hadith case final h?) (strings.hadithOfDay, h),
    ],
  ];
  return [
    Positioned(
      left: 0,
      right: 0,
      top: 28,
      child: DateBlock(b, size: 32, align: CrossAxisAlignment.center),
    ),
    Positioned(
      left: 0,
      right: 0,
      top: 132,
      child: Center(child: Clock(b, size: 168, weight: FontWeight.w200)),
    ),
    Positioned(
      left: 0,
      right: 0,
      top: 330,
      child: inlineCountdown(b, size: 30, center: true),
    ),
    Positioned(
      left: 44,
      right: 44,
      top: 398,
      child: PrayerList(b, rowHeight: 66),
    ),
    if (cards.isNotEmpty)
      Positioned(
        left: 28,
        right: 28,
        top: 830,
        bottom: 28,
        child: Column(
          children: [
            for (final (label, passage) in cards)
              Expanded(
                child: PassageCard(
                  label: label,
                  passage: passage,
                  textSize: cards.length > 1 ? 30 : 36,
                  card: false,
                ),
              ),
          ],
        ),
      ),
  ];
}
