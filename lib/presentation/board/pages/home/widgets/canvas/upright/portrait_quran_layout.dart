import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/inline_countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/quran_panel.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_list.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_strip.dart';

/// The Quran on the upright 720×1280 canvas (a phone). "quranSide": the
/// reader on top, below a hairline the date, clock and countdown beside the
/// six times as a list. "quranBand": the reader on top, the clock and the
/// times at the bottom as large as on the upright times designs.
List<Widget> portraitQuranLayout(ScreenDesignEnum design, Board b) =>
    design == ScreenDesignEnum.quranSide
    ? [
        Positioned(
          left: 28,
          right: 28,
          top: 20,
          bottom: 470,
          child: QuranPanel(b),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 446,
          child: Container(height: 1, color: AppPalette.hairline),
        ),
        Positioned(
          left: 28,
          width: 300,
          bottom: 30,
          height: 390,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DateBlock(b, size: 22),
              const SizedBox(height: 8),
              Clock(b, size: 76),
              const SizedBox(height: 10),
              Countdown(
                b,
                labelSize: 14,
                digitSize: 42,
                align: CrossAxisAlignment.start,
              ),
            ],
          ),
        ),
        Positioned(
          left: 340,
          right: 20,
          bottom: 30,
          height: 390,
          child: Center(child: PrayerList(b, rowHeight: 54, fajrGap: 34)),
        ),
      ]
    : [
        Positioned(
          left: 28,
          right: 28,
          top: 20,
          bottom: 290,
          child: QuranPanel(b),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 216,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Clock(b, size: 54),
              const Spacer(),
              inlineCountdown(b, size: 20),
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
