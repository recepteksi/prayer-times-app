import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/quran/enums/repeat_mode_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/quran/read_models/quran_title_read_model.dart';
import 'package:prayer_times_tv/domain/quran/rules/listening_rules.dart';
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
/// Haşr 18); others keep the MP3. Streaming waits for `isOnline`. Without
/// the text (`QuranModule` could not load it) the session is not [available].
///
/// Every ayah reached is saved (whole Quran and passages), so the reading goes
/// on from there after the app is closed or the power goes. [start] trims the
/// queue entry it begins in to that ayah ([_entire] = the untrimmed one, put
/// back when the reading leaves it); [previousAyah] and [restart] reach the
/// ayahs before it. Between a choice and [start] nothing is saved
/// ([_following]): the old reading may still move.
///
/// [applyListening] sets the volume, speed and repeater, as in the Quran app.
/// A reading that starts inside the saved range starts at its first ayah; a
/// new range before the trimmed start puts the ayahs before it back.
class QuranSessionService implements QuranSessionInterface {
  QuranSessionService(
    this._settings,
    this._text,
    AudioCatalog catalog,
    VoiceFilesInterface? files,
    Future<bool> Function() isOnline, {
    QuranPlayer? player,
  }) : catalog = catalog,
       player = player ?? QuranPlayer(catalog),
       voices = VoiceDownloadService(catalog, files) {
    this.player
      ..localFile = voices.localFile
      ..fallbackReciterId = catalog.reciters.firstOrNull?.id
      ..canStream = isOnline
      ..silentWordCounts = (AyahRange r) async => <int>[
        for (int a = r.from; a <= r.to; a++)
          (await text.ayah(r.surah, a)).words.length,
      ];
    if (kIsWeb && BrowserBridge.canPlayOpus()) {
      this.player.resolveOnline = (Clip c) async => c.url == null
          ? null
          : await BrowserBridge.audioBlobUrl(c.url!, bytes: c.bytes);
    }
    this.player.rangeIndex.addListener(_onRange);
    this.player.position.addListener(_savePlace);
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
  int _trimmed = 0;
  AyahRange? _entire;
  bool _following = false;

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
    int from = 1;
    if (_whole) {
      final int first = s.quranSurah.clamp(1, QuranRules.surahCount);
      final int ayah = s.quranAyah.clamp(1, text.ayahCount(first));
      for (final SurahInfo surah in text.surahs) {
        queue.add(AyahRange(surah.number, 1, surah.ayahCount));
        owner.add(surah.number);
      }
      start = first - 1;
      from = ayah;
    } else {
      final int first = s.quranPassage.clamp(0, passages.length - 1);
      for (int k = 0; k < passages.length; k++) {
        final int i = (first + k) % passages.length;
        for (final AyahRange r in passages[i].ranges) {
          queue.add(r);
          owner.add(i);
        }
      }
      final int at = passages[first].ranges.indexWhere(
        (AyahRange r) => r.contains(s.quranSurah, s.quranAyah),
      );
      if (at >= 0) {
        start = at;
        from = s.quranAyah;
      }
    }
    if (_inRange(s, queue[start].surah, from)) from = s.quranRepeatFrom;
    _queue = queue;
    _owner = owner;
    _startAt(start, from);
    _following = true;
    applyListening();
    await player.play(
      queue,
      reciterId: reciter?.id ?? CharConstants.empty,
      start: start,
      paused: paused,
    );
  }

  @override
  void applyListening() {
    final BoardSettingsReadModel s = _s;
    player
      ..setVolume(s.quranVolume)
      ..setSpeed(s.quranSpeed.factor)
      ..setRepeat(
        QuranRepeat(
          switch (s.quranRepeat) {
            RepeatModeEnum.off => QuranRepeatMode.off,
            RepeatModeEnum.ayah => QuranRepeatMode.ayah,
            RepeatModeEnum.range => QuranRepeatMode.range,
            RepeatModeEnum.all => QuranRepeatMode.all,
          },
          surah: s.quranRepeatSurah,
          from: s.quranRepeatFrom,
          to: s.quranRepeatTo,
          times: s.quranRepeatTimes,
          gapMs: s.quranRepeatGap * ListeningRules.msPerSecond,
        ),
      );
    final AyahRange? entire = _entire;
    final int i = player.rangeIndex.value;
    if (entire != null &&
        i == _trimmed &&
        i < _queue.length &&
        s.quranRepeat == RepeatModeEnum.range &&
        s.quranRepeatSurah == entire.surah &&
        s.quranRepeatFrom < _queue[i].from) {
      _untrim();
      _startAt(i, s.quranRepeatFrom);
      unawaited(player.jumpTo(i));
    }
  }

  static bool _inRange(BoardSettingsReadModel s, int surah, int ayah) =>
      s.quranRepeat == RepeatModeEnum.range &&
      s.quranRepeatSurah == surah &&
      ayah >= s.quranRepeatFrom &&
      ayah <= s.quranRepeatTo;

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
    if (i == _trimmed) _untrim();
    return player.jumpTo(i);
  }

  void _startAt(int index, int ayah) {
    final AyahRange r = _queue[index];
    _trimmed = index;
    _entire = ayah > r.from && ayah <= r.to ? r : null;
    if (_entire != null) _queue[index] = AyahRange(r.surah, ayah, r.to);
  }

  void _onRange() {
    if (player.rangeIndex.value != _trimmed) _untrim();
    _savePlace();
  }

  void _untrim() {
    final AyahRange? entire = _entire;
    if (entire == null) return;
    _queue[_trimmed] = entire;
    _entire = null;
  }

  void _savePlace() {
    final ReadingPosition? p = player.position.value;
    final int i = player.rangeIndex.value;
    if (!_following || p == null || i >= _queue.length) return;
    if (!_queue[i].contains(p.surah, p.ayah)) return;
    final BoardSettingsReadModel s = _s;
    final int passage = _whole ? s.quranPassage : _owner[i];
    if (s.quranSurah == p.surah &&
        s.quranAyah == p.ayah &&
        s.quranPassage == passage) {
      return;
    }
    _settings.write(
      s.copyWith(quranPassage: passage, quranSurah: p.surah, quranAyah: p.ayah),
    );
  }

  @override
  Future<void> previousAyah() async {
    final ReadingPosition? p = player.position.value;
    final int i = player.rangeIndex.value;
    if (p == null ||
        _entire == null ||
        i != _trimmed ||
        p.ayah > _queue[i].from) {
      player.previousAyah();
      return;
    }
    _untrim();
    _startAt(i, p.ayah - 1);
    await player.jumpTo(i);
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
    _following = false;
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
  void choosePassage(int index) {
    _following = false;
    final AyahRange first = passages[index].ranges.first;
    _settings.write(
      _s.copyWith(
        quranPassage: index,
        quranSurah: first.surah,
        quranAyah: first.from,
      ),
    );
  }

  @override
  void chooseWhole(int surah, {required int ayah}) {
    _following = false;
    _settings.write(
      _s.copyWith(quranPassage: -1, quranSurah: surah, quranAyah: ayah),
    );
  }
}
