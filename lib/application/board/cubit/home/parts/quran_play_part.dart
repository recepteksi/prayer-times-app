import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/application/quran/use_cases/choose_reading_use_case.dart';
import 'package:prayer_times_tv/application/quran/use_cases/choose_reciter_use_case.dart';
import 'package:prayer_times_tv/application/quran/use_cases/control_quran_use_case.dart';
import 'package:prayer_times_tv/application/quran/use_cases/cycle_quran_option_use_case.dart';
import 'package:prayer_times_tv/application/quran/use_cases/manage_voice_use_case.dart';
import 'package:prayer_times_tv/application/quran/use_cases/sync_quran_use_case.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_control_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_option_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/voice_action_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/quran/rules/quran_rules.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';

/// The Quran on the board. [session] is null when the Quran text could not be
/// loaded; the board then has no Quran mode. [onScreen] starts or stops the
/// reading as its design comes and goes. [control]: a remote key or bar button
/// for the reading; false when nothing is read. The browser starts sound only
/// after a key press or tap ([gesture]); the bar's ⏯ ([barTogglePause]) must
/// not pause what that same tap just started ([_gestureGrace]). [pickReading]:
/// a row of the reading picker: a passage, or a surah (then which ayah, unless
/// it has only one). [remoteReading]: what a paired phone chose to read,
/// checked against this TV's passages and the Quran's surahs and ayahs (a bad
/// choice is left alone), read at once when a Quran screen is up.
/// [cycleOption]: a Kur'an menu row one step on.
@injectable
class QuranPlayPart {
  QuranPlayPart(
    this._syncQuran,
    this._controlQuran,
    this._cycleQuranOption,
    this._chooseReciter,
    this._chooseReading,
    this._manageVoice,
    QuranSessionInterface session,
  ) : session = session.available ? session : null;

  static const Duration _gestureGrace = Duration(seconds: 2);

  final SyncQuranUseCase _syncQuran;
  final ControlQuranUseCase _controlQuran;
  final CycleQuranOptionUseCase _cycleQuranOption;
  final ChooseReciterUseCase _chooseReciter;
  final ChooseReadingUseCase _chooseReading;
  final ManageVoiceUseCase _manageVoice;
  final QuranSessionInterface? session;
  late final HomeCubit _home;
  StreamSubscription<void>? _voices;
  DateTime? _soundStartedAt;

  void attach(HomeCubit home) => _home = home;

  void start() =>
      _voices = session?.voices.changes.listen((_) => _home.refreshView());

  Future<bool> send(QuranControlEnum control) => _controlQuran(control);

  Future<void> onScreen({required bool restart}) async {
    if (session == null) return;
    final bool onScreen = _home.settings.design.isQuran;
    final bool started = await _syncQuran(onScreen: onScreen, restart: restart);
    if (_home.isClosed) return;
    if (started) {
      _home.ticker.soon();
    } else if (!_home.settings.design.isQuran) {
      _home.ticker.quranWait = null;
    }
  }

  Future<bool> control(QuranControlEnum control) async {
    final bool handled = await _controlQuran(control);
    if (handled) _home.ticker.soon();
    _home.refreshView();
    return handled;
  }

  void barTogglePause() {
    final DateTime? started = _soundStartedAt;
    if (started != null && DateTime.now().difference(started) < _gestureGrace) {
      return;
    }
    unawaited(control(QuranControlEnum.togglePause));
  }

  void gesture() {
    final QuranSessionInterface? q = session;
    if (q != null && q.player.needsGesture.value) {
      q.player.resume();
      _soundStartedAt = DateTime.now();
    }
  }

  void cycleOption(QuranOptionEnum option) =>
      _home.emitBoard(settings: _cycleQuranOption(option));

  Future<void> chooseReciter(String id, {bool backToMenu = true}) async {
    final Future<void> started = _chooseReciter(id);
    if (backToMenu) {
      _home.showMenu(BoardMenuEnum.quran);
    } else {
      _home.refreshView();
    }
    await started;
    _played();
  }

  Future<void> pickReading(int index) async {
    final QuranSessionInterface? q = session;
    if (q == null) return;
    if (index < q.passages.length) {
      _home.showMenu(BoardMenuEnum.quran);
      await _chooseReading(passage: index);
      return _played();
    }
    final int surah = index - q.passages.length + ValueConstants.one;
    if (q.text.surah(surah).ayahCount == ValueConstants.one) {
      return pickAyah(surah, ValueConstants.one);
    }
    _home.showMenu(BoardMenuEnum.ayah, ayahSurah: surah);
  }

  Future<void> remoteReading(BoardSettingsReadModel to) async {
    final QuranSessionInterface? q = session;
    if (q == null) return;
    final int surah = to.quranSurah;
    final bool known =
        surah >= ValueConstants.one &&
        surah <= QuranRules.surahCount &&
        to.quranAyah >= ValueConstants.one &&
        to.quranAyah <= q.text.surah(surah).ayahCount &&
        to.quranPassage < q.passages.length;
    if (!known) return;
    if (!_home.settings.design.isQuran) {
      return to.wholeQuran
          ? q.chooseWhole(surah, ayah: to.quranAyah)
          : q.choosePassage(to.quranPassage);
    }
    await _chooseReading(
      passage: to.wholeQuran ? null : to.quranPassage,
      surah: surah,
      ayah: to.quranAyah,
    );
    _played();
  }

  Future<void> pickAyah(int surah, int ayah) async {
    _home.showMenu(BoardMenuEnum.quran);
    await _chooseReading(surah: surah, ayah: ayah);
    _played();
  }

  void voiceAction(VoiceActionEnum action, String reciterId) {
    _manageVoice(action, reciterId);
    if (action == VoiceActionEnum.delete) _home.askDelete(null);
  }

  void _played() {
    _home.ticker.soon();
    _home.refreshView();
  }

  Future<void> dispose() async {
    await _voices?.cancel();
    final QuranSessionInterface? q = session;
    Future<void>.microtask(() => q?.stop());
  }
}
