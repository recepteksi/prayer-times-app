import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// A design's name, in the menu and when switching designs.
String screenDesignCopy(ScreenDesignEnum design) => switch (design) {
  ScreenDesignEnum.classic => strings.designClassic,
  ScreenDesignEnum.balanced => strings.designBalanced,
  ScreenDesignEnum.verse => strings.designVerse,
  ScreenDesignEnum.ayah => strings.designAyah,
  ScreenDesignEnum.hadith => strings.designHadith,
  ScreenDesignEnum.clock => strings.designClock,
  ScreenDesignEnum.mihrab => strings.designMihrab,
  ScreenDesignEnum.timeline => strings.designTimeline,
  ScreenDesignEnum.simple => strings.designSimple,
  ScreenDesignEnum.announcement => strings.designAnnouncement,
  ScreenDesignEnum.weather => strings.designWeather,
  ScreenDesignEnum.quranSide => strings.designQuranSide,
  ScreenDesignEnum.quranBand => strings.designQuranBand,
};
