import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/arch_painter.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/day_column.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/fajr_badge.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/inline_countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/passage_card.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/prayer_grid.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/prayer_list.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/prayer_strip.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/time_cell.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times_row.dart';

/// A times design on the upright 720×1280 canvas (a phone). Each keeps the
/// character of its TV layout, so a swipe is a visible change:
/// "Klasik" big countdown and 2×3 tiles over the mosque; "Dengeli" a list
/// and the verse and hadith as cards; "Ayet" the texts first with a slim
/// strip; "Saat" a very large clock; "Mihrap" the arch holding the clock,
/// times on both sides below; "Gün çizelgesi" the day as a line from top
/// to bottom; "Sade" calm and centred with the prayer of the day (its plain
/// times row is laid out at TV width and scaled to fit).
List<Widget> portraitTimesLayout(ScreenDesignEnum design, Board b) =>
    switch (design) {
      ScreenDesignEnum.balanced => _balanced(b),
      ScreenDesignEnum.verse => _verse(b),
      ScreenDesignEnum.clock => _clock(b),
      ScreenDesignEnum.mihrab => _mihrab(b),
      ScreenDesignEnum.timeline => _timeline(b),
      ScreenDesignEnum.simple => _simple(b),
      _ => _classic(b),
    };

Widget _header(Board b, {double date = 30, double clock = 104}) => Positioned(
  left: 28,
  right: 28,
  top: 22,
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: DateBlock(b, size: date)),
      Clock(b, size: clock),
    ],
  ),
);

List<Widget> _classic(Board b) => [
  _header(b),
  Positioned(
    left: 0,
    right: 0,
    top: 300,
    child: Countdown(b, labelSize: 26, digitSize: 120),
  ),
  Positioned(left: 14, right: 14, top: 812, child: PrayerGrid(b)),
];

List<Widget> _balanced(Board b) {
  final d = b.daily;
  return [
    Positioned(
      left: 28,
      right: 28,
      top: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DateBlock(b, size: 28),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Clock(b, size: 96),
              const Spacer(),
              Countdown(
                b,
                labelSize: 15,
                digitSize: 48,
                align: CrossAxisAlignment.end,
              ),
            ],
          ),
        ],
      ),
    ),
    Positioned(
      left: 24,
      right: 24,
      top: 252,
      child: PrayerList(b, rowHeight: 54),
    ),
    if (d != null)
      Positioned(
        left: 20,
        right: 20,
        top: 618,
        bottom: 20,
        child: Column(
          children: [
            if (d.verse != null)
              Expanded(
                child: PassageCard(
                  label: strings.verseOfDay,
                  passage: d.verse!,
                  textSize: 30,
                ),
              ),
            if (d.verse != null && d.hadith != null) const SizedBox(height: 10),
            if (d.hadith != null)
              Expanded(
                child: PassageCard(
                  label: strings.hadithOfDay,
                  passage: d.hadith!,
                  textSize: 30,
                ),
              ),
          ],
        ),
      ),
  ];
}

List<Widget> _verse(Board b) {
  final d = b.daily;
  return [
    Positioned(
      left: 28,
      right: 28,
      top: 20,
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
    if (d != null)
      Positioned(
        left: 28,
        right: 28,
        top: 170,
        bottom: 214,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (d.verse != null)
              Expanded(
                child: PassageCard(
                  label: strings.verseOfDay,
                  passage: d.verse!,
                  textSize: 40,
                  card: false,
                ),
              ),
            if (d.verse != null && d.hadith != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Container(
                  height: 1,
                  color: AppPalette.white.withValues(alpha: .1),
                ),
              ),
            if (d.hadith != null)
              Expanded(
                child: PassageCard(
                  label: strings.hadithOfDay,
                  passage: d.hadith!,
                  textSize: 40,
                  card: false,
                ),
              ),
          ],
        ),
      ),
    Positioned(
      left: 10,
      right: 10,
      bottom: 16,
      child: PrayerStrip(b, height: 170, gap: 6),
    ),
  ];
}

List<Widget> _clock(Board b) => [
  Positioned(
    left: 0,
    right: 0,
    top: 40,
    child: DateBlock(b, size: 34, align: CrossAxisAlignment.center),
  ),
  Positioned(
    left: 0,
    right: 0,
    top: 230,
    child: Center(
      child: FittedBox(child: Clock(b, size: 190, weight: FontWeight.w200)),
    ),
  ),
  Positioned(
    left: 0,
    right: 0,
    top: 500,
    child: inlineCountdown(b, size: 36, center: true),
  ),
  Positioned(
    left: 10,
    right: 10,
    top: 900,
    child: PrayerStrip(b, height: 190, gap: 6),
  ),
];

List<Widget> _mihrab(Board b) => [
  const Positioned.fill(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: ArchPainter(
          left: 120,
          right: 600,
          top: 70,
          spring: 300,
          bottom: 700,
          starY: 44,
        ),
      ),
    ),
  ),
  Positioned(
    left: 140,
    right: 140,
    top: 300,
    child: Column(
      children: [
        DateBlock(b, size: 24, align: CrossAxisAlignment.center),
        const SizedBox(height: 22),
        Clock(b, size: 100),
        const SizedBox(height: 22),
        Countdown(b, labelSize: 16, digitSize: 54),
      ],
    ),
  ),
  for (final (side, from, to) in [(-1, 0, 3), (1, 3, b.count)])
    Positioned(
      left: side < 0 ? 24 : 380,
      width: 316,
      top: 730,
      bottom: 16,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: side < 0 ? Alignment.topRight : Alignment.topLeft,
        child: Column(
          crossAxisAlignment: side < 0
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            for (var i = from; i < to; i++) ...[
              if (i > from) const SizedBox(height: 22),
              TimeCell(
                b,
                i,
                align: side < 0 ? TextAlign.right : TextAlign.left,
              ),
              if (i == 0 && b.fajrPrayer != null) FajrBadge(b, size: 20),
            ],
          ],
        ),
      ),
    ),
];

List<Widget> _timeline(Board b) => [
  _header(b, date: 28, clock: 96),
  Positioned(
    left: 0,
    right: 0,
    top: 190,
    child: Countdown(b, labelSize: 22, digitSize: 96),
  ),
  Positioned(left: 40, right: 40, top: 420, bottom: 40, child: DayColumn(b)),
];

List<Widget> _simple(Board b) {
  final dua = b.daily?.prayer;
  return [
    Positioned(
      left: 0,
      right: 0,
      top: 44,
      child: DateBlock(b, size: 30, align: CrossAxisAlignment.center),
    ),
    Positioned(
      left: 0,
      right: 0,
      top: 170,
      child: Center(child: Clock(b, size: 150, weight: FontWeight.w200)),
    ),
    Positioned(
      left: 0,
      right: 0,
      top: 380,
      child: inlineCountdown(b, size: 30, center: true),
    ),
    if (dua != null)
      Positioned(
        left: 36,
        right: 36,
        top: 470,
        bottom: 260,
        child: PassageCard(
          label: strings.prayerOfDay,
          passage: dua,
          textSize: 34,
          card: false,
        ),
      ),
    Positioned(
      left: 8,
      right: 8,
      bottom: 60,
      height: 100,
      child: FittedBox(
        child: SizedBox(width: 1260, height: 160, child: TimesRow(b)),
      ),
    ),
  ];
}
