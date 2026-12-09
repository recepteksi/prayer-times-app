import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';

/// Background per design: where the mosque stands and how large, or none.
({double horizonY, double mosqueScale}) backdropOf(ScreenDesignEnum d) =>
    switch (d) {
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
