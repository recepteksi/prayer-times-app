/// Which panel is open over the board: the settings, the Quran menu, its
/// reciter list or voices, the location picker, the reading picker, or the
/// first-ayah picker of a surah, or the background photo picker. [wide]:
/// a menu of many rows (settings, Quran), in two columns on a landscape
/// screen so that it fits the 720-px canvas. [picker]: a panel that moves
/// its own focus (the board's keys leave it alone). [parent]: where Back
/// goes; null = Back closes the menu.
enum BoardMenuEnum {
  settings,
  quran,
  readers,
  voices,
  place,
  reading,
  ayah,
  background;

  bool get wide => this == settings || this == quran;

  bool get picker => switch (this) {
    place || reading || ayah || background => true,
    settings || quran || readers || voices => false,
  };

  BoardMenuEnum? get parent => switch (this) {
    place || background => settings,
    ayah => reading,
    reading || readers || voices => quran,
    settings || quran => null,
  };
}
