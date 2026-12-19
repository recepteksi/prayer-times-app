/// Screen layouts chosen with ◂ ▸ or in the menu. [ayah] and [hadith] give
/// the day's verse or hadith the whole screen (since 1.19, for the
/// slideshow too). The others show the times; [isQuran] marks the two that recite the Quran (sound plays only
/// while one of them is on screen). [announcement] is the TV's own
/// announcement in large type: ◂ ▸ reach it only while there is one
/// (`BoardSettingsReadModel.modeDesigns`), and only a TV can write one.
enum ScreenDesignEnum {
  classic,
  balanced,
  verse,
  ayah,
  hadith,
  clock,
  mihrab,
  timeline,
  simple,
  announcement,
  quranSide,
  quranBand;

  bool get isQuran => this == quranSide || this == quranBand;
}
