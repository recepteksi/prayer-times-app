import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/upright/portrait_quran_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/upright/portrait_times_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/announcement_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/balanced_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/classic_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/clock_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/mihrab_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/quran_band_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/quran_side_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/reading_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/simple_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/timeline_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/verse_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/weather_layout.dart';

/// Foreground of the board for [design] on the 1280×720 canvas, or on the
/// upright 720×1280 one when [portrait] (a phone). The footer, menu and
/// notices are drawn on top by the home screen.
List<Widget> designLayout(
  ScreenDesignEnum design,
  Board b, {
  bool portrait = false,
}) => portrait
    ? design.isQuran
          ? portraitQuranLayout(design, b)
          : [Positioned.fill(child: PortraitTimesLayout(design, b))]
    : switch (design) {
        ScreenDesignEnum.classic => classicLayout(b),
        ScreenDesignEnum.balanced => balancedLayout(b),
        ScreenDesignEnum.verse => verseLayout(b),
        ScreenDesignEnum.ayah => readingLayout(b, verse: true),
        ScreenDesignEnum.hadith => readingLayout(b, verse: false),
        ScreenDesignEnum.clock => clockLayout(b),
        ScreenDesignEnum.mihrab => mihrabLayout(b),
        ScreenDesignEnum.timeline => timelineLayout(b),
        ScreenDesignEnum.simple => simpleLayout(b),
        ScreenDesignEnum.announcement => announcementLayout(b),
        ScreenDesignEnum.weather => weatherLayout(b),
        ScreenDesignEnum.quranSide => quranSideLayout(b),
        ScreenDesignEnum.quranBand => quranBandLayout(b),
      };
