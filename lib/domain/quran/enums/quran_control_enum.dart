/// What the remote, the control bar or the Quran menu does to the reading:
/// pause or go on, hear the ayah again, the next or previous ayah, the
/// recitation's own volume, the passage from its start, and [pause] /
/// [resume] for the app leaving or coming back to the front ([resume] also
/// starts sound a browser held back until a key press or tap).
enum QuranControlEnum {
  togglePause,
  replayAyah,
  nextAyah,
  previousAyah,
  volumeUp,
  volumeDown,
  restart,
  pause,
  resume,
}
