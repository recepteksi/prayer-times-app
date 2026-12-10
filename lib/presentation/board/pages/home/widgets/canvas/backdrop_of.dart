import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';

/// Background per design: where the mosque stands and how large, or none.
/// [portrait]: on the upright 720×1280 canvas (a phone).
({double horizonY, double mosqueScale}) backdropOf(
  ScreenDesignEnum d, {
  bool portrait = false,
}) => portrait
    ? switch (d) {
        ScreenDesignEnum.classic => (horizonY: 790, mosqueScale: .7),
        ScreenDesignEnum.clock => (horizonY: 850, mosqueScale: .62),
        _ => (horizonY: 1280, mosqueScale: 0),
      }
    : switch (d) {
        ScreenDesignEnum.classic => (horizonY: 492, mosqueScale: 1),
        ScreenDesignEnum.clock => (horizonY: 560, mosqueScale: .7),
        ScreenDesignEnum.balanced ||
        ScreenDesignEnum.verse ||
        ScreenDesignEnum.mihrab ||
        ScreenDesignEnum.timeline ||
        ScreenDesignEnum.simple ||
        ScreenDesignEnum.quranSide ||
        ScreenDesignEnum.quranBand => (horizonY: 720, mosqueScale: 0),
      };
