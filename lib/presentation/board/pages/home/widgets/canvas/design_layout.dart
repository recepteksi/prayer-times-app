import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/balanced_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/classic_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/mihrab_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/portrait_quran_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/portrait_times_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/quran_band_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/quran_side_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/simple_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/timeline_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/verse_layout.dart';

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
          : portraitTimesLayout(design, b)
    : switch (design) {
        ScreenDesignEnum.classic => classicLayout(b),
        ScreenDesignEnum.balanced => balancedLayout(b),
        ScreenDesignEnum.verse => verseLayout(b),
        ScreenDesignEnum.clock => clockLayout(b),
        ScreenDesignEnum.mihrab => mihrabLayout(b),
        ScreenDesignEnum.timeline => timelineLayout(b),
        ScreenDesignEnum.simple => simpleLayout(b),
        ScreenDesignEnum.quranSide => quranSideLayout(b),
        ScreenDesignEnum.quranBand => quranBandLayout(b),
      };
