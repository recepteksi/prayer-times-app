/// Screen layouts chosen with ◂ ▸ or in the menu. The first seven show the
/// times; [isQuran] marks the two that recite the Quran (sound plays only
/// while one of them is on screen).
enum ScreenDesignEnum {
  classic,
  balanced,
  verse,
  clock,
  mihrab,
  timeline,
  simple,
  quranSide,
  quranBand;

  bool get isQuran => this == quranSide || this == quranBand;
}
