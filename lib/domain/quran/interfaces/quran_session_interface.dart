import 'package:prayer_times_tv/domain/quran/interfaces/voice_downloads_interface.dart';
import 'package:prayer_times_tv/domain/quran/read_models/quran_title_read_model.dart';
import 'package:quran_sync/quran_sync.dart';

/// The board's side of quran_sync: the passage list, what to read, the
/// reciter, and where the whole-Quran reading got to. The reading choices
/// are kept in the settings.
///
/// [available] is false when the Quran text could not be loaded (the board
/// then has no Quran mode). [lang] follows the board's language. [reciter]
/// is the chosen one; [playingReciter] the one heard now (the default reciter
/// stands in where the chosen one has no recording). [start] reads the chosen
/// passage (then the following ones) or the whole Quran from the ayah last
/// reached; `paused` shows it and waits. [restart] reads the passage, or the
/// surah, from its start; [previousAyah] goes one ayah back. [titleOf] names what queue entry `index` belongs to;
/// [readingTitle] names the current choice. [pickerIndex] is the choice as a
/// picker row: passages first, then the 114 surahs. [applyListening] gives
/// the player the saved volume, speed and repeater ([start] does it too).
abstract interface class QuranSessionInterface {
  bool get available;

  QuranText get text;

  AudioCatalog get catalog;

  QuranPlayer get player;

  List<Passage> get passages;

  VoiceDownloadsInterface get voices;

  QuranLang get lang;

  Reciter? get reciter;

  Reciter? get playingReciter;

  int get pickerIndex;

  QuranTitleReadModel get readingTitle;

  Future<void> start({required bool paused});

  Future<void> stop();

  Future<void> restart();

  Future<void> previousAyah();

  void applyListening();

  QuranTitleReadModel titleOf(int index);

  String surahName(int surah);

  String passageLabel(Passage passage);

  void chooseReciter(String id);

  void choosePassage(int index);

  void chooseWhole(int surah, {required int ayah});
}
