import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/background/use_cases/choose_background_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/clear_backgrounds_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/download_backgrounds_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/list_backgrounds_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/load_background_preview_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/read_background_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/update_backgrounds_use_case.dart';
import 'package:prayer_times_tv/application/board/use_cases/read_board_use_case.dart';
import 'package:prayer_times_tv/application/board/use_cases/read_network_time_use_case.dart';
import 'package:prayer_times_tv/application/daily/use_cases/get_daily_entry_use_case.dart';
import 'package:prayer_times_tv/application/device/use_cases/check_online_use_case.dart';
import 'package:prayer_times_tv/application/device/use_cases/read_device_status_use_case.dart';
import 'package:prayer_times_tv/application/device/use_cases/run_device_action_use_case.dart';
import 'package:prayer_times_tv/application/device/use_cases/send_device_texts_use_case.dart';
import 'package:prayer_times_tv/application/place/use_cases/change_place_use_case.dart';
import 'package:prayer_times_tv/application/place/use_cases/list_districts_use_case.dart';
import 'package:prayer_times_tv/application/place/use_cases/list_provinces_use_case.dart';
import 'package:prayer_times_tv/application/place/use_cases/locate_place_use_case.dart';
import 'package:prayer_times_tv/application/quran/use_cases/choose_reading_use_case.dart';
import 'package:prayer_times_tv/application/quran/use_cases/choose_reciter_use_case.dart';
import 'package:prayer_times_tv/application/quran/use_cases/control_quran_use_case.dart';
import 'package:prayer_times_tv/application/quran/use_cases/cycle_quran_option_use_case.dart';
import 'package:prayer_times_tv/application/quran/use_cases/manage_voice_use_case.dart';
import 'package:prayer_times_tv/application/quran/use_cases/sync_quran_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/exchange_remote_use_case.dart';
import 'package:prayer_times_tv/application/settings/use_cases/read_settings_use_case.dart';
import 'package:prayer_times_tv/application/settings/use_cases/save_settings_use_case.dart';
import 'package:prayer_times_tv/application/telemetry/use_cases/send_ping_use_case.dart';
import 'package:prayer_times_tv/application/times/use_cases/sync_times_use_case.dart';
import 'package:prayer_times_tv/application/update/use_cases/check_app_update_use_case.dart';
import 'package:prayer_times_tv/application/update/use_cases/open_store_update_use_case.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_download_read_model.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_images_read_model.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/board/enums/board_message_enum.dart';
import 'package:prayer_times_tv/domain/board/read_models/board_message_read_model.dart';
import 'package:prayer_times_tv/domain/board/read_models/board_read_model.dart';
import 'package:prayer_times_tv/domain/board/rules/board_clock_rules.dart';
import 'package:prayer_times_tv/domain/board/rules/network_time_rules.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_entry_read_model.dart';
import 'package:prayer_times_tv/domain/device/enums/device_action_enum.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_control_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_option_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/voice_action_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_colors_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_font_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/fajr_mode_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_margin_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_map_rules.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_rules.dart';
import 'package:prayer_times_tv/domain/update/enums/update_result_enum.dart';
import 'package:prayer_times_tv/domain/update/read_models/update_check_read_model.dart';
import 'package:prayer_times_tv/domain/update/rules/update_rules.dart';

part 'home_state.dart';

/// The home page's state and the app's only timer.
///
/// The timer is a one-shot re-armed on each second boundary — sooner while
/// the Quran is recited, at the next word — and cancelled while another app
/// is in front ([background]), so the board then uses no CPU and makes no
/// sound. [clock] moves every second (only the seconds digits and the
/// countdowns listen); the [HomeState] changes once a minute, or when
/// something happens.
///
/// Every tick reads the device's clock afresh, and the next tick is armed in
/// `finally`, so a failing step never stops the clock. Every app lifecycle
/// change also reads the clock again and restarts the timer ([syncClock]).
/// The board model holds no time, so a new minute often gives an equal
/// state: every board emit bumps `revision`, or "HH:MM" (read from [clock]
/// at build) froze while the seconds ran on (a mosque TV showed 17:52 at
/// 18:03, 2026-12-12). The device clock itself may be wrong on a cheap TV:
/// each new minute and lifecycle change also asks the internet for the time
/// (`NetworkTimeRules`) and adds the difference to every reading.
///
/// Once a minute it may also download the times (when the stored data runs
/// out, online, not tried recently: every [_syncRetryGrew] after a new year
/// arrived, [_syncRetrySame] when it was the same year again,
/// [_syncRetryFailed] after a failure), look for an app update
/// ([UpdateRules]), send the anonymous ping and take paired phones' changes
/// (each use case keeps its own schedule; a change takes the menu's steps).
///
/// [quran] is null when the Quran text could not be loaded; the board then
/// has no Quran mode. The browser starts sound only after a key press or tap
/// ([gesture]); the control bar's ⏯ must not pause what that same tap just
/// started ([_gestureGrace]).
///
/// [start]: Starts the board: the timer, the TV's status, the day's content,
/// a download if one is due, and the Quran when its design is on screen.
/// [background]: Another app came to the front: no timer, no sound.
/// [foreground]: The board is in front again (a permission may have been
/// granted meanwhile).
/// [checkUpdateNow]: The menu's "check for an app update" (a Google Play /
/// App Store copy only asks its store; [openStoreUpdate] opens the store).
/// When it fails, the connection is checked at that moment: "check the
/// internet" only when there is none, else "the server or store did not
/// answer" with the reason.
/// [switchDesign]: ◂ ▸: the next or previous design of the current mode; its
/// name shows for a moment (`announce`).
/// [switchMode]: Times mode ⇄ Quran mode, back to the design last used there.
/// [cycleFajrMode]: automatic → winter → summer → automatic.
/// [cycleQuranOption]: a Kur'an menu row one step on (listening, text sizes).
/// [cycleLanguage]: The next language; the page sends the Android side its
/// texts in it ([sendDeviceTexts]).
/// [syncNow]: The menu's "update now": the times download, unless one is
/// running.
/// [changePlace]: Switches only after the new place's official table is
/// downloaded.
/// [locatePlace]: "Use my location": the phone's position → the nearest
/// district → [changePlace]. A device with a location service (a phone,
/// tablet, or such a TV box; not the browser) also asks once by itself at
/// start (`locationAsked`).
/// [openMenu]: OK on the board: the settings, or on a Quran design the Quran
/// menu.
/// [showMenu]: Opens `menu` in the panel already shown, keeping the message.
/// [askDelete]: A voice's delete was pressed once; the next press deletes.
/// [openBackgrounds]: The background picker: the site's photo list
/// ([photoChoices]), each preview ([photoPreviews]), then every photo at full
/// size ([photoDownload]), all kept on the device; it goes on when the menu
/// closes. [updateBackgrounds]: the list again, without the photos the site
/// took away, and the new ones downloaded.
/// [pickBackground]: A photo: its full-size crops are read (or downloaded),
/// then it is behind the board ([photo]); null = the default sky.
/// [clearBackgrounds]: every downloaded preview and photo is deleted except
/// the photo in use.
/// [closeMenu]: Back to the board; a reading paused by the menu goes on.
/// [controlQuran]: A remote key or bar button for the reading; false when
/// nothing is read.
/// [barTogglePause]: The bar's ⏯, unless the same tap just started the sound.
/// [gesture]: A key press or tap: browsers start held-back sound only on one.
/// [showControls]: Mouse or touch: the control bar shows for a while.
/// [overBar]: The pointer is over the bar: it stays up.
/// [pickReading]: A row of the reading picker: a passage, or a surah (then
/// which ayah, unless it has only one).
@injectable
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this._readBoard,
    this._readSettings,
    this._saveSettings,
    this._dailyEntry,
    this._syncTimes,
    this._changePlace,
    this._locatePlace,
    this._listProvinces,
    this._listDistricts,
    this._readDevice,
    this._runDevice,
    this._online,
    this._sendTexts,
    this._checkUpdate,
    this._openStoreUpdate,
    this._ping,
    this._syncQuran,
    this._controlQuran,
    this._cycleQuranOption,
    this._chooseReciter,
    this._chooseReading,
    this._manageVoice,
    this._networkTime,
    this._device,
    this._listBackgrounds,
    this._loadPreview,
    this._chooseBackground,
    this._readBackground,
    this._clearBackgrounds,
    this._downloadBackgrounds,
    this._updateBackgrounds,
    this._exchangeRemote,
    QuranSessionInterface quran,
  ) : quran = quran.available ? quran : null,
      clock = ValueNotifier<DateTime>(BoardClockRules.turkey(DateTime.now())),
      super(
        HomeBoardState(
          board: _readBoard(
            now: BoardClockRules.turkey(DateTime.now()),
            device: DeviceStatusReadModel.unknown,
          ),
          status: const HomeStatus(),
        ),
      );

  static const Duration _designNameFor = Duration(seconds: 4);
  static const Duration _controlsFor = Duration(seconds: 8);
  static const Duration _syncRetryGrew = Duration(hours: 6);
  static const Duration _syncRetrySame = Duration(hours: 24);
  static const Duration _syncRetryFailed = Duration(minutes: 30);
  static const Duration _soon = Duration(milliseconds: 50);
  static const Duration _gestureGrace = Duration(seconds: 2);
  static const Duration _fullScreenSettle = Duration(milliseconds: 600);
  static const int _msPerSecond = 1000;
  static const int _armSlackMs = 5;

  final ReadBoardUseCase _readBoard;
  final ReadSettingsUseCase _readSettings;
  final SaveSettingsUseCase _saveSettings;
  final GetDailyEntryUseCase _dailyEntry;
  final SyncTimesUseCase _syncTimes;
  final ChangePlaceUseCase _changePlace;
  final LocatePlaceUseCase _locatePlace;
  final ListProvincesUseCase _listProvinces;
  final ListDistrictsUseCase _listDistricts;
  final ReadDeviceStatusUseCase _readDevice;
  final RunDeviceActionUseCase _runDevice;
  final CheckOnlineUseCase _online;
  final SendDeviceTextsUseCase _sendTexts;
  final CheckAppUpdateUseCase _checkUpdate;
  final OpenStoreUpdateUseCase _openStoreUpdate;
  final SendPingUseCase _ping;
  final SyncQuranUseCase _syncQuran;
  final ControlQuranUseCase _controlQuran;
  final CycleQuranOptionUseCase _cycleQuranOption;
  final ChooseReciterUseCase _chooseReciter;
  final ChooseReadingUseCase _chooseReading;
  final ManageVoiceUseCase _manageVoice;
  final ReadNetworkTimeUseCase _networkTime;
  final DeviceInterface _device;
  final ListBackgroundsUseCase _listBackgrounds;
  final LoadBackgroundPreviewUseCase _loadPreview;
  final ChooseBackgroundUseCase _chooseBackground;
  final ReadBackgroundUseCase _readBackground;
  final ClearBackgroundsUseCase _clearBackgrounds;
  final DownloadBackgroundsUseCase _downloadBackgrounds;
  final UpdateBackgroundsUseCase _updateBackgrounds;
  final ExchangeRemoteUseCase _exchangeRemote;

  final QuranSessionInterface? quran;
  final ValueNotifier<DateTime> clock;
  final ValueNotifier<BackgroundImagesReadModel?> photo =
      ValueNotifier<BackgroundImagesReadModel?>(null);
  final ValueNotifier<List<BackgroundOptionReadModel>> photoChoices =
      ValueNotifier<List<BackgroundOptionReadModel>>(
        const <BackgroundOptionReadModel>[],
      );
  final ValueNotifier<Map<String, Uint8List>> photoPreviews =
      ValueNotifier<Map<String, Uint8List>>(const <String, Uint8List>{});
  final ValueNotifier<BackgroundDownloadReadModel?> photoDownload =
      ValueNotifier<BackgroundDownloadReadModel?>(null);
  bool _savingPhoto = false;
  int _photoRound = 0;
  StreamSubscription<void>? _photoDownloads;

  Timer? _timer;
  Duration? _quranWait;
  StreamSubscription<void>? _voices;
  DateTime? _designNameUntil;
  DateTime? _controlsUntil;
  bool _overBar = false;
  DateTime? _soundStartedAt;
  DateTime _nextSyncAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _nextUpdateAt = DateTime.now().add(UpdateRules.firstCheckAfter);
  Duration _offset = Duration.zero;
  DateTime _nextTimeAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _locating = false;
  (DateTime, BoardLanguageEnum)? _dailyFor;

  DateTime get _now => clock.value;

  BoardSettingsReadModel get _settings => _readSettings();

  bool get usesPointer => _device.usesPointer;

  bool get isWeb => _device.isWeb;

  Future<void> start() async {
    if (usesPointer) _controlsUntil = _now.add(_controlsFor);
    _voices = quran?.voices.changes.listen((_) => _refresh());
    _emitStatus(state.status.copyWith(controlsShown: _controlsUntil != null));
    unawaited(_showKeptPhoto());
    _arm();
    await _refreshBoard();
    unawaited(_refreshDevice());
    unawaited(_maybeSync());
    unawaited(_quranOnScreen(restart: false));
  }

  Future<void> _showKeptPhoto() async {
    final BackgroundImagesReadModel? kept = await _readBackground();
    if (!isClosed && kept != null) photo.value ??= kept;
  }

  void background() {
    _timer?.cancel();
    _timer = null;
    unawaited(_controlQuran(QuranControlEnum.pause));
  }

  void foreground() {
    unawaited(_controlQuran(QuranControlEnum.resume));
    syncClock();
    unawaited(_refreshDevice());
  }

  void syncClock() {
    _timer?.cancel();
    _timer = null;
    _tick();
    unawaited(_checkNetworkTime());
  }

  DateTime _deviceNow() => DateTime.now().add(_offset);

  Future<void> _checkNetworkTime() async {
    final DateTime asked = DateTime.now();
    if (asked.isBefore(_nextTimeAt)) return;
    _nextTimeAt = asked.add(
      isWeb ? NetworkTimeRules.checkGapWeb : NetworkTimeRules.checkGap,
    );
    final Duration? measured = await _networkTime();
    if (isClosed || measured == null) return;
    final Duration next = NetworkTimeRules.settle(_offset, measured);
    if (next == _offset) return;
    _offset = next;
    _timer?.cancel();
    _timer = null;
    _tick();
  }

  void _arm() {
    _timer?.cancel();
    Duration wait = Duration(
      milliseconds: _msPerSecond - _deviceNow().millisecond + _armSlackMs,
    );
    final Duration? q = _quranWait;
    if (q != null && q < wait) wait = q;
    _timer = Timer(wait, _tick);
  }

  void _tickSoon() {
    _quranWait = _soon;
    _arm();
  }

  void _tick() {
    if (isClosed) return;
    try {
      _step();
    } finally {
      if (!isClosed) _arm();
    }
  }

  void _step() {
    _quranWait = quran?.player.tick();
    final DateTime prev = clock.value;
    final DateTime now = BoardClockRules.turkey(_deviceNow());
    if (now.second == prev.second &&
        now.minute == prev.minute &&
        now.difference(prev).inSeconds.abs() < 2) {
      return;
    }
    clock.value = now;
    final bool nameGone =
        _designNameUntil != null && now.isAfter(_designNameUntil!);
    if (nameGone) _designNameUntil = null;
    final bool barGone =
        _controlsUntil != null && !_overBar && now.isAfter(_controlsUntil!);
    if (barGone) _controlsUntil = null;
    if (nameGone || barGone) {
      _emitStatus(
        state.status.copyWith(
          designNameShown: _designNameUntil != null,
          controlsShown: _controlsUntil != null,
        ),
      );
    }
    final bool newMinute =
        now.minute != prev.minute ||
        now.hour != prev.hour ||
        now.day != prev.day;
    if (newMinute) {
      unawaited(_refreshBoard());
      unawaited(_maybeSync());
      unawaited(_maybeCheckUpdate());
      unawaited(_checkNetworkTime());
      unawaited(_ping(version: state.board.device.version));
      unawaited(_exchangeRemote(apply: applyRemote, shows: () => _settings));
    }
  }

  void _emitStatus(HomeStatus status) {
    if (!isClosed) emit(state.withStatus(status));
  }

  void _refresh() {
    if (isClosed) return;
    emit(
      state
          .withBoard(state.board.copyWith(settings: _readSettings()))
          .withStatus(
            state.status.copyWith(revision: state.status.revision + 1),
          ),
    );
  }

  void _emitBoard({BoardSettingsReadModel? settings}) {
    if (isClosed) return;
    emit(
      state
          .withBoard(
            _readBoard(
              now: _now,
              device: state.board.device,
              daily: state.board.daily,
            ).copyWith(settings: settings),
          )
          .withStatus(
            state.status.copyWith(revision: state.status.revision + 1),
          ),
    );
  }

  Future<void> _refreshBoard() async {
    _emitBoard();
    final DateTime day = DateTime(_now.year, _now.month, _now.day);
    final BoardLanguageEnum language = _settings.language;
    if (_dailyFor == (day, language)) return;
    _dailyFor = (day, language);
    final DailyEntryReadModel? daily = await _dailyEntry(
      now: _now,
      language: language,
    );
    if (isClosed || _dailyFor != (day, language)) return;
    emit(state.withBoard(state.board.copyWith(daily: daily)));
  }

  Future<void> _refreshDevice() async {
    final DeviceStatusReadModel device = await _readDevice();
    if (isClosed) return;
    emit(state.withBoard(state.board.copyWith(device: device)));
    if (!isWeb && device.canLocate && !_settings.locationAsked) {
      _saveSettings(_settings.copyWith(locationAsked: true));
      unawaited(locatePlace());
    }
    if (state.status.updateNeedsPermission &&
        device.canInstall &&
        !state.status.checkingUpdate) {
      await checkUpdateNow();
    }
  }

  void _say(BoardMessageReadModel message) {
    final HomeState s = state;
    if (s is HomeMenuState && !isClosed) {
      emit(
        HomeMenuState(
          board: s.board,
          status: s.status,
          menu: s.menu,
          message: message,
          confirmDeleteId: s.confirmDeleteId,
          ayahSurah: s.ayahSurah,
        ),
      );
    }
  }

  Future<void> _maybeSync() async {
    if (state.status.syncing ||
        !state.board.needsDownload ||
        DateTime.now().isBefore(_nextSyncAt)) {
      return;
    }
    if (await _online()) await _sync(manual: false);
  }

  Future<void> _sync({required bool manual}) async {
    if (isClosed) return;
    _emitStatus(state.status.copyWith(syncing: true));
    if (manual) _say(const BoardMessageReadModel(BoardMessageEnum.downloading));
    final Either<Failure, ({int days, bool grew, bool upToDate})> result =
        await _syncTimes(now: _now);
    if (isClosed) return;
    switch (result) {
      case Left():
        _nextSyncAt = DateTime.now().add(_syncRetryFailed);
        _say(const BoardMessageReadModel(BoardMessageEnum.downloadFailed));
      case Right(:final ({int days, bool grew, bool upToDate}) value):
        _nextSyncAt = DateTime.now().add(
          value.grew ? _syncRetryGrew : _syncRetrySame,
        );
        _say(
          value.grew || value.upToDate
              ? BoardMessageReadModel(
                  BoardMessageEnum.daysSaved,
                  count: value.days,
                )
              : const BoardMessageReadModel(BoardMessageEnum.alreadyUpToDate),
        );
    }
    _emitStatus(state.status.copyWith(syncing: false));
    _emitBoard();
  }

  Future<void> applyRemote(Map<String, Object?> patch) async {
    final BoardSettingsReadModel was = _settings;
    final BoardSettingsReadModel to = SettingsMapRules.merge(was, patch);
    _saveAndShow(SettingsMapRules.merge(was, SettingsMapRules.plain(patch)));
    quran?.applyListening();
    if (to.language != was.language) unawaited(_refreshBoard());
    unawaited(_quranOnScreen(restart: false));
    if (to.place != was.place) await changePlace(to.place, menu: false);
    if (to.quranReciter case final String r when r != was.quranReciter) {
      if (!isClosed) await chooseReciter(r, backToMenu: false);
    }
    if (to.background == was.background || isClosed) return;
    await pickBackground(await _listBackgrounds.find(to.background));
  }

  Future<void> _maybeCheckUpdate() async {
    if (state.status.checkingUpdate ||
        state.status.updateInstalling ||
        DateTime.now().isBefore(_nextUpdateAt) ||
        UpdateRules.nearPrayer(
          state.board.today.minutes,
          _now.hour * Duration.minutesPerHour + _now.minute,
        )) {
      return;
    }
    if (await _online()) await _update(manual: false);
  }

  Future<void> openStoreUpdate() async {
    if (!await _openStoreUpdate() && !isClosed) {
      _say(const BoardMessageReadModel(BoardMessageEnum.storeNotOpened));
    }
  }

  Future<void> checkUpdateNow() async {
    if (state.status.checkingUpdate) return;
    await _update(manual: true);
  }

  Future<void> _update({required bool manual}) async {
    _emitStatus(state.status.copyWith(checkingUpdate: true));
    if (manual) {
      _say(const BoardMessageReadModel(BoardMessageEnum.checkingUpdate));
    }
    final UpdateCheckReadModel r = await _checkUpdate(force: manual);
    if (isClosed) return;
    if (r.result == UpdateResultEnum.notConfigured) {
      _emitStatus(state.status.copyWith(checkingUpdate: false));
      if (manual) {
        _say(const BoardMessageReadModel(BoardMessageEnum.updateNotConfigured));
      }
      return;
    }
    _nextUpdateAt = DateTime.now().add(
      r.result == UpdateResultEnum.error
          ? UpdateRules.retryAfter
          : UpdateRules.checkEvery,
    );
    final bool installing = r.result == UpdateResultEnum.installing;
    final bool needsPermission = r.result == UpdateResultEnum.needsPermission;
    final bool inStore = r.result == UpdateResultEnum.inStore;
    _emitStatus(
      state.status.copyWith(
        checkingUpdate: false,
        updateInstalling: installing,
        updateNeedsPermission: needsPermission,
        storeVersion: inStore
            ? r.version
            : r.result == UpdateResultEnum.none
            ? CharConstants.empty
            : null,
      ),
    );
    _emitBoard(settings: _readSettings());
    final bool offline =
        manual && r.result == UpdateResultEnum.error && !await _online();
    if (isClosed) return;
    if (manual || needsPermission || r.result == UpdateResultEnum.blocked) {
      _say(
        BoardMessageReadModel(
          switch (r.result) {
            UpdateResultEnum.none => BoardMessageEnum.appUpToDate,
            UpdateResultEnum.installing => BoardMessageEnum.updateInstalling,
            UpdateResultEnum.needsPermission =>
              BoardMessageEnum.updateNeedsPermission,
            UpdateResultEnum.blocked => BoardMessageEnum.updateBlocked,
            UpdateResultEnum.inStore => BoardMessageEnum.updateInStore,
            UpdateResultEnum.error when !offline =>
              BoardMessageEnum.updateCheckFailed,
            UpdateResultEnum.error ||
            UpdateResultEnum.notConfigured => BoardMessageEnum.updateFailed,
          },
          detail: r.version,
          reason: inStore ? r.store.name : r.why,
        ),
      );
    }
    if (installing) {
      Future<void>.delayed(UpdateRules.installTimeout, () {
        if (!isClosed) {
          _emitStatus(state.status.copyWith(updateInstalling: false));
        }
      });
    }
  }

  void _saveAndShow(BoardSettingsReadModel next) {
    _saveSettings(next);
    _emitBoard(settings: next);
  }

  Future<void> _quranOnScreen({required bool restart}) async {
    if (quran == null) return;
    final bool started = await _syncQuran(
      onScreen: _settings.design.isQuran,
      restart: restart,
    );
    if (isClosed) return;
    if (started) {
      _tickSoon();
    } else if (!_settings.design.isQuran) {
      _quranWait = null;
    }
  }

  void switchDesign(int step, {bool announce = true}) {
    _designNameUntil = announce ? _now.add(_designNameFor) : null;
    _saveAndShow(
      _settings.withDesign(
        SettingsRules.cycle(_settings.modeDesigns, _settings.design, step),
      ),
    );
    _emitStatus(
      state.status.copyWith(designNameShown: _designNameUntil != null),
    );
    unawaited(_quranOnScreen(restart: false));
  }

  void switchMode() {
    if (quran == null) return;
    _designNameUntil = _now.add(_designNameFor);
    _saveAndShow(
      _settings.withDesign(
        _settings.lastDesign(quran: !_settings.design.isQuran),
      ),
    );
    _emitStatus(state.status.copyWith(designNameShown: true));
    unawaited(_quranOnScreen(restart: false));
  }

  void cycleColors() => _saveAndShow(
    _settings.copyWith(
      colors: SettingsRules.cycle(BoardColorsEnum.values, _settings.colors, 1),
    ),
  );

  void cycleFont() => _saveAndShow(
    _settings.copyWith(
      font: SettingsRules.cycle(BoardFontEnum.values, _settings.font, 1),
    ),
  );

  void cycleMargin() => _saveAndShow(
    _settings.copyWith(
      margin: SettingsRules.cycle(ScreenMarginEnum.values, _settings.margin, 1),
    ),
  );

  void cycleQuranOption(QuranOptionEnum option) =>
      _emitBoard(settings: _cycleQuranOption(option));

  void cycleFajrMode() => _saveAndShow(
    _settings.copyWith(
      fajrMode: SettingsRules.cycle(FajrModeEnum.values, _settings.fajrMode, 1),
    ),
  );

  void cycleLanguage() {
    _saveAndShow(
      _settings.copyWith(
        language: SettingsRules.cycle(
          BoardLanguageEnum.values,
          _settings.language,
          1,
        ),
      ),
    );
    unawaited(_refreshBoard());
  }

  void sendDeviceTexts(Map<String, String> texts) => _sendTexts(texts);

  Future<void> syncNow() async {
    if (!state.status.syncing) await _sync(manual: true);
  }

  Future<void> deviceAction(DeviceActionEnum action) async {
    final DeviceStatusReadModel device = await _runDevice(action);
    if (isClosed) return;
    emit(state.withBoard(state.board.copyWith(device: device)));
    if (action == DeviceActionEnum.toggleFullScreen) {
      Future<void>.delayed(
        _fullScreenSettle,
        () =>
            _emitStatus(state.status.copyWith(fullScreen: _device.fullScreen)),
      );
    }
  }

  Future<Either<Failure, List<ProvinceEntity>>> provinces() => _listProvinces();

  Future<Either<Failure, List<PlaceEntity>>> districts(
    ProvinceEntity province,
  ) => _listDistricts(province);

  Future<void> changePlace(PlaceEntity next, {bool menu = true}) async {
    if (menu) showMenu(BoardMenuEnum.settings);
    if (next == state.board.place || state.status.syncing) return;
    _emitStatus(state.status.copyWith(syncing: true));
    _say(
      BoardMessageReadModel(
        BoardMessageEnum.placeDownloading,
        detail: next.label,
      ),
    );
    final Either<Failure, int> result = await _changePlace(next, now: _now);
    if (isClosed) return;
    if (result.isRight) _nextSyncAt = DateTime.fromMillisecondsSinceEpoch(0);
    _emitStatus(state.status.copyWith(syncing: false));
    _emitBoard(settings: _readSettings());
    _say(
      BoardMessageReadModel(
        result.isRight
            ? BoardMessageEnum.placeChanged
            : BoardMessageEnum.placeNeedsInternet,
        detail: next.label,
      ),
    );
  }

  Future<void> locatePlace() async {
    if (_locating || state.status.syncing) return;
    _locating = true;
    _say(const BoardMessageReadModel(BoardMessageEnum.locating));
    final Either<Failure, PlaceEntity> found = await _locatePlace();
    _locating = false;
    if (isClosed) return;
    switch (found) {
      case Left<Failure, PlaceEntity>(value: final Failure f):
        _say(BoardMessageReadModel(BoardMessageEnum.ofLocation(f.messageKey)));
      case Right<Failure, PlaceEntity>(value: final PlaceEntity place)
          when place == state.board.place:
        _say(
          BoardMessageReadModel(
            BoardMessageEnum.locationSame,
            detail: place.label,
          ),
        );
      case Right<Failure, PlaceEntity>(value: final PlaceEntity place):
        await changePlace(place);
    }
  }

  void openMenu({bool quranMenu = false}) {
    _designNameUntil = null;
    emit(
      HomeMenuState(
        board: state.board,
        status: state.status.copyWith(
          designNameShown: false,
          fullScreen: _device.fullScreen,
        ),
        menu: quranMenu && quran != null
            ? BoardMenuEnum.quran
            : BoardMenuEnum.settings,
      ),
    );
    unawaited(_refreshDevice());
  }

  void showMenu(BoardMenuEnum menu, {int? ayahSurah}) {
    final HomeState s = state;
    emit(
      HomeMenuState(
        board: s.board,
        status: s.status,
        menu: menu,
        message: s is HomeMenuState ? s.message : null,
        ayahSurah: ayahSurah,
      ),
    );
  }

  Future<void> openBackgrounds() async {
    final HomeState s = state;
    emit(
      HomeMenuState(
        board: s.board,
        status: s.status,
        menu: BoardMenuEnum.background,
      ),
    );
    await _fetchPhotos(_listBackgrounds());
  }

  Future<void> updateBackgrounds() async {
    if (_savingPhoto) return;
    _photoRound++;
    _say(const BoardMessageReadModel(BoardMessageEnum.backgroundsUpdating));
    await _stopPhotoDownload();
    if (isClosed) return;
    photoDownload.value = null;
    await _fetchPhotos(_updateBackgrounds());
  }

  Future<void> _fetchPhotos(
    Future<List<BackgroundOptionReadModel>> read,
  ) async {
    final int round = ++_photoRound;
    final List<BackgroundOptionReadModel> list = await read;
    if (isClosed || round != _photoRound) return;
    photoChoices.value = list;
    for (final BackgroundOptionReadModel o in list) {
      if (photoPreviews.value.containsKey(o.id)) continue;
      final Uint8List? bytes = await _loadPreview(o);
      if (isClosed || round != _photoRound) return;
      if (bytes != null) {
        photoPreviews.value = <String, Uint8List>{
          ...photoPreviews.value,
          o.id: bytes,
        };
      }
    }
    await _stopPhotoDownload();
    if (isClosed || round != _photoRound || list.isEmpty) return;
    _photoDownloads = _downloadBackgrounds(list)
        .listen((BackgroundDownloadReadModel d) => photoDownload.value = d);
  }

  Future<void> _stopPhotoDownload() async => _photoDownloads?.cancel();

  Future<void> pickBackground(BackgroundOptionReadModel? option) async {
    if (_savingPhoto) return;
    if (option == null) {
      await _chooseBackground(null);
      if (isClosed) return;
      photo.value = null;
      _emitBoard(settings: _readSettings());
      closeMenu();
      return;
    }
    _savingPhoto = true;
    final String name = _settings.language == BoardLanguageEnum.tr
        ? option.nameTr
        : option.nameEn;
    _say(
      BoardMessageReadModel(
        BoardMessageEnum.backgroundDownloading,
        detail: name,
      ),
    );
    final BackgroundImagesReadModel? images = await _chooseBackground(option);
    _savingPhoto = false;
    if (isClosed) return;
    if (images == null) {
      _say(
        BoardMessageReadModel(BoardMessageEnum.backgroundFailed, detail: name),
      );
      return;
    }
    photo.value = images;
    _emitBoard(settings: _readSettings());
    closeMenu();
  }

  Future<void> clearBackgrounds() async {
    if (_savingPhoto) return;
    _photoRound++;
    await _stopPhotoDownload();
    if (isClosed) return;
    photoDownload.value = null;
    _clearBackgrounds();
    final String kept = _readSettings().background;
    photoPreviews.value = <String, Uint8List>{
      for (final MapEntry<String, Uint8List> e in photoPreviews.value.entries)
        if (e.key == kept) e.key: e.value,
    };
    _say(const BoardMessageReadModel(BoardMessageEnum.backgroundsCleared));
  }

  void askDelete(String? reciterId) {
    final HomeState s = state;
    if (s is! HomeMenuState) return;
    emit(
      HomeMenuState(
        board: s.board,
        status: s.status,
        menu: s.menu,
        message: s.message,
        confirmDeleteId: reciterId,
      ),
    );
  }

  void closeMenu() {
    unawaited(_controlQuran(QuranControlEnum.resume));
    emit(HomeBoardState(board: state.board, status: state.status));
  }

  Future<bool> controlQuran(QuranControlEnum control) async {
    final bool handled = await _controlQuran(control);
    if (handled) _tickSoon();
    _refresh();
    return handled;
  }

  void barTogglePause() {
    final DateTime? started = _soundStartedAt;
    if (started != null && DateTime.now().difference(started) < _gestureGrace) {
      return;
    }
    unawaited(controlQuran(QuranControlEnum.togglePause));
  }

  void gesture() {
    final QuranSessionInterface? q = quran;
    if (q != null && q.player.needsGesture.value) {
      q.player.resume();
      _soundStartedAt = DateTime.now();
    }
  }

  void showControls() {
    _controlsUntil = _now.add(_controlsFor);
    if (!state.status.controlsShown) {
      _emitStatus(state.status.copyWith(controlsShown: true));
    }
  }

  set overBar(bool value) => _overBar = value;

  Future<void> chooseReciter(String id, {bool backToMenu = true}) async {
    final Future<void> started = _chooseReciter(id);
    if (backToMenu) {
      showMenu(BoardMenuEnum.quran);
    } else {
      _refresh();
    }
    await started;
    _tickSoon();
    _refresh();
  }

  Future<void> pickReading(int index) async {
    final QuranSessionInterface? q = quran;
    if (q == null) return;
    if (index < q.passages.length) {
      showMenu(BoardMenuEnum.quran);
      await _chooseReading(passage: index);
      _tickSoon();
      _refresh();
      return;
    }
    final int surah = index - q.passages.length + 1;
    if (q.text.surah(surah).ayahCount == 1) return pickAyah(surah, 1);
    showMenu(BoardMenuEnum.ayah, ayahSurah: surah);
  }

  Future<void> pickAyah(int surah, int ayah) async {
    showMenu(BoardMenuEnum.quran);
    await _chooseReading(surah: surah, ayah: ayah);
    _tickSoon();
    _refresh();
  }

  void voiceAction(VoiceActionEnum action, String reciterId) {
    _manageVoice(action, reciterId);
    if (action == VoiceActionEnum.delete) askDelete(null);
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _voices?.cancel();
    unawaited(_stopPhotoDownload());
    final QuranSessionInterface? q = quran;
    Future<void>.microtask(() => q?.stop());
    clock.dispose();
    photo.dispose();
    photoChoices.dispose();
    photoPreviews.dispose();
    photoDownload.dispose();
    return super.close();
  }
}
