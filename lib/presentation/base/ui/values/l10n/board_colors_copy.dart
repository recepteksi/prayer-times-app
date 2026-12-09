import 'package:prayer_times_tv/domain/settings/enums/board_colors_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// A colour theme's name in the menu.
String boardColorsCopy(BoardColorsEnum colors) => switch (colors) {
  BoardColorsEnum.navyGold => strings.colorsNavyGold,
  BoardColorsEnum.emerald => strings.colorsEmerald,
  BoardColorsEnum.iznik => strings.colorsIznik,
  BoardColorsEnum.silver => strings.colorsSilver,
  BoardColorsEnum.rose => strings.colorsRose,
  BoardColorsEnum.earth => strings.colorsEarth,
};
