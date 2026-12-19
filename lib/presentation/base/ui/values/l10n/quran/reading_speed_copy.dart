import 'package:prayer_times_tv/domain/quran/enums/reading_speed_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// A reading speed as the menus and the phone's manage screen show it.
String readingSpeedCopy(ReadingSpeedEnum speed) => switch (speed) {
  ReadingSpeedEnum.half => strings.speedHalf,
  ReadingSpeedEnum.slow => strings.speedSlow,
  ReadingSpeedEnum.normal => strings.speedNormal,
  ReadingSpeedEnum.brisk => strings.speedBrisk,
  ReadingSpeedEnum.fast => strings.speedFast,
  ReadingSpeedEnum.twice => strings.speedTwice,
};
