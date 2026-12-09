import 'package:flutter/foundation.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/quran/read_models/quran_title_read_model.dart';
import 'package:prayer_times_tv/domain/quran/rules/quran_rules.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/infrastructure/platform/browser_bridge.dart';
import 'package:prayer_times_tv/infrastructure/platform/voice_files_interface.dart';
import 'package:prayer_times_tv/infrastructure/quran/services/voice_download_service.dart';
import 'package:quran_sync/quran_sync.dart';

/// quran_sync wired for the board: the text, the reciters ([audioDir]
/// index.json), the player and the voice downloads. The passages are the
/// chosen reciter's own aşr recordings (none: only the whole Quran); a
/// passage plays its recording, the whole Quran the surah files. A new
/// reciter keeps the passage when it recorded it too; else the whole Quran is
/// read from where the passage starts.
///
/// The first reciter (Altıkulaç, the default) reads what the chosen one
/// lacks. Browsers that play Opus fetch our own Opus copy into memory (Drive
/// refuses `<audio src>`, and MP3 seeking in Chrome was 2.6 s off at
/// Haşr 18); others keep the MP3. Streaming waits for `isOnline`. In the
/// whole Quran, each surah reached is saved, so the reading goes on from
/// there after a power cut. Without the text (`QuranModule` could not load
/// it) the session is not [available].
class QuranSessionService implements QuranSessionInterface {
  QuranSessionService(
    this._settings,
    this._text,
    AudioCatalog catalog,
    VoiceFilesInterface? files,
    Future<bool> Function() isOnline,
  ) : catalog = catalog,
      player = QuranPlayer(catalog),
      voices = VoiceDownloadService(catalog, files) {
    player
      ..localFile = voices.localFile
      ..fallbackReciterId = catalog.reciters.firstOrNull?.id
      ..canStream = isOnline
      ..silentWordCounts = (AyahRange r) async => <int>[
        for (int a = r.from; a <= r.to; a++)
          (await text.ayah(r.surah, a)).words.length,
      ];
    if (kIsWeb && BrowserBridge.canPlayOpus()) {
      player.resolveOnline = (Clip c) async => c.url == null
          ? null
          : await BrowserBridge.audioBlobUrl(c.url!, bytes: c.bytes);
    }
    player.rangeIndex.addListener(_saveProgress);
  }

  static const String audioDir = 'assets/quran_audio';

  final SettingsRepositoryInterface _settings;
  final QuranText? _text;

  @override
  final AudioCatalog catalog;

  @override
  final QuranPlayer player;

  final Map<String, List<Passage>> _passages = <String, List<Passage>>{};

  @override
  List<Passage> get passages => _passagesOf(reciter);

  List<Passage> _passagesOf(Reciter? r) => r == null
      ? const <Passage>[]
      : _passages.putIfAbsent(r.id, () => QuranRules.recordedPassages(r.clips));

  @override
  final VoiceDownloadService voices;

  List<AyahRange> _queue = const <AyahRange>[];
  List<int> _owner = const <int>[];

  BoardSettingsReadModel get _s => _settings.read();

  bool get _whole => _s.wholeQuran || passages.isEmpty;

  @override
  bool get available => _text != null;

  @override
  QuranText get text => _text!;

  @override
  QuranLang get lang =>
      _s.language == BoardLanguageEnum.en ? QuranLang.en : QuranLang.tr;

  @override
  Reciter? get reciter =>
      catalog.reciter(_s.quranReciter ?? CharConstants.empty);

  @override
  Reciter? get playingReciter => player.playingReciter.value ?? reciter;

  @override
  int get pickerIndex =>
      _whole ? passages.length + _s.quranSurah - 1 : _s.quranPassage;

  @override
  QuranTitleReadModel get readingTitle => _whole
      ? QuranTitleReadModel(
          whole: true,
          name: _s.quranAyah > 1
              ? '${surahName(_s.quranSurah)} ${_s.quranAyah}'
              : surahName(_s.quranSurah),
        )
      : QuranTitleReadModel(
          whole: false,
          name: passageLabel(
            passages[_s.quranPassage.clamp(0, passages.length - 1)],
          ),
        );

  @override
  Future<void> start({required bool paused}) async {
    final BoardSettingsReadModel s = _s;
    final List<AyahRange> queue = <AyahRange>[];
    final List<int> owner = <int>[];
    int start = 0;
    if (_whole) {
      final int first = s.quranSurah.clamp(1, QuranRules.surahCount);
      final int ayah = s.quranAyah.clamp(1, text.ayahCount(first));
      for (final SurahInfo surah in text.surahs) {
        queue.add(
          AyahRange(
            surah.number,
            surah.number == first ? ayah : 1,
            surah.ayahCount,
          ),
        );
        owner.add(surah.number);
      }
      start = first - 1;
    } else {
      final int first = s.quranPassage.clamp(0, passages.length - 1);
      for (int k = 0; k < passages.length; k++) {
        final int i = (first + k) % passages.length;
        for (final AyahRange r in passages[i].ranges) {
          queue.add(r);
          owner.add(i);
        }
      }
    }
    _queue = queue;
    _owner = owner;
    await player.play(
      queue,
      reciterId: reciter?.id ?? CharConstants.empty,
      start: start,
      paused: paused,
    );
  }

  @override
  Future<void> stop() => player.stop();

  @override
  Future<void> restart() {
    int i = player.rangeIndex.value;
    if (i >= _owner.length) return Future<void>.value();
    while (i > 0 && _owner[i - 1] == _owner[i]) {
      i--;
    }
    if (player.userPaused.value) player.togglePause();
    return player.jumpTo(i);
  }

  void _saveProgress() {
    final int i = player.rangeIndex.value;
    if (!_whole || i >= _queue.length) return;
    final int surah = _queue[i].surah;
    if (surah != _s.quranSurah) {
      _settings.write(_s.copyWith(quranSurah: surah, quranAyah: 1));
    }
  }

  @override
  QuranTitleReadModel titleOf(int index) => index >= _owner.length
      ? const QuranTitleReadModel(whole: false, name: CharConstants.empty)
      : _whole
      ? QuranTitleReadModel(whole: true, name: surahName(_owner[index]))
      : QuranTitleReadModel(
          whole: false,
          name: passageLabel(passages[_owner[index]]),
        );

  @override
  String surahName(int surah) => text.surah(surah).name(lang);

  @override
  String passageLabel(Passage passage) =>
      QuranRules.passageLabel(passage, surahName, text.ayahCount);

  @override
  void chooseReciter(String id) {
    final BoardSettingsReadModel s = _s;
    if (_whole) {
      _settings.write(s.copyWith(quranReciter: id));
      return;
    }
    final Passage now = passages[s.quranPassage.clamp(0, passages.length - 1)];
    final int kept = _passagesOf(catalog.reciter(id))
        .indexWhere((Passage p) => p.spec == now.spec);
    final AyahRange first = now.ranges.first;
    _settings.write(
      kept >= 0
          ? s.copyWith(quranReciter: id, quranPassage: kept)
          : s.copyWith(
              quranReciter: id,
              quranPassage: -1,
              quranSurah: first.surah,
              quranAyah: first.from,
            ),
    );
  }

  @override
  void choosePassage(int index) =>
      _settings.write(_s.copyWith(quranPassage: index));

  @override
  void chooseWhole(int surah, {required int ayah}) => _settings.write(
    _s.copyWith(quranPassage: -1, quranSurah: surah, quranAyah: ayah),
  );
}
