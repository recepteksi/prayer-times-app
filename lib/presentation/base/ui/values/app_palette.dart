import 'package:flutter/painting.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_colors_enum.dart';

/// Every colour the board uses. A theme is one calm accent plus a tint for
/// the dark background ([apply] sets both before the board is rebuilt;
/// [tinted] moves a background colour towards the tint, unchanged for navy).
///
/// [ink] is the text, [muted] the secondary text, [hairline] the thin lines;
/// [background] is behind everything, [panel] the menus, [glass] the
/// control bar and pills, [cornerGlass] the corner button, [scrim] darkens
/// the board under a menu, [card] the cards, [cardShade] their lower half,
/// [timeline] the day line, [warning] the wrong-clock notice, [focusInk] the
/// text on a focused (accent) button, [white] the faint fills, [mosque] the
/// silhouette. [tabular] keeps figures from jumping as they change.
///
/// Over a background photo ([photo], set with [apply]) the whole photo is
/// darkened by [photoShade], and tiles and text boxes get a see-through
/// black [box] (else [box] is the usual faint white fill), so the text keeps
/// its contrast on any photo.
abstract final class AppPalette {
  static const Color ink = Color(0xFFF3EEE4);
  static const Color muted = Color(0xFF9AA3B5);
  static const Color hairline = Color(0x14FFFFFF);
  static const Color background = Color(0xFF05080F);
  static const Color black = Color(0xFF000000);
  static const Color panel = Color(0xFF0E1628);
  static const Color glass = Color(0xF00E1628);
  static const Color cornerGlass = Color(0xCC0E1628);
  static const Color scrim = Color(0xCC03060D);
  static const Color card = Color(0xFF0C1424);
  static const Color cardShade = Color(0xFF060B18);
  static const Color timeline = Color(0xFF0B1222);
  static const Color warning = Color(0xEE3A1D12);
  static const Color focusInk = Color(0xFF14100A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color mosque = Color(0xFF02040A);
  static const List<FontFeature> tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];
  static const double _tintAmount = .6;
  static const Color photoShade = Color(0x94000000);
  static const Color _photoBox = Color(0xA6000000);
  static const Color _plainBox = Color(0x0BFFFFFF);

  static const Map<BoardColorsEnum, (Color, Color?)> _themes =
      <BoardColorsEnum, (Color, Color?)>{
        BoardColorsEnum.navyGold: (Color(0xFFE0B25B), null),
        BoardColorsEnum.emerald: (Color(0xFFE3C27A), Color(0xFF07291F)),
        BoardColorsEnum.iznik: (Color(0xFF72C6C9), Color(0xFF061F2E)),
        BoardColorsEnum.silver: (Color(0xFFCDD3DD), Color(0xFF111317)),
        BoardColorsEnum.rose: (Color(0xFFDDA3A0), Color(0xFF221322)),
        BoardColorsEnum.earth: (Color(0xFFD9A06C), Color(0xFF221A12)),
      };

  static Color accent = _themes[BoardColorsEnum.navyGold]!.$1;
  static Color? _tint;
  static bool photo = false;

  static Color get box => photo ? _photoBox : _plainBox;

  static void apply(BoardColorsEnum colors, {bool photo = false}) {
    final (Color, Color?) theme = _themes[colors]!;
    accent = theme.$1;
    _tint = theme.$2;
    AppPalette.photo = photo;
  }

  static Color tinted(Color c) =>
      _tint == null ? c : Color.lerp(c, _tint, _tintAmount)!;
}
