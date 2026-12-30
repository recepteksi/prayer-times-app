import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/cubit/home/parts/clock_part.dart';
import 'package:prayer_times_tv/application/board/cubit/home/parts/device_part.dart';
import 'package:prayer_times_tv/application/board/cubit/home/parts/look_part.dart';
import 'package:prayer_times_tv/application/board/cubit/home/parts/menu_part.dart';
import 'package:prayer_times_tv/application/board/cubit/home/parts/night_part.dart';
import 'package:prayer_times_tv/application/board/cubit/home/parts/photos_part.dart';
import 'package:prayer_times_tv/application/board/cubit/home/parts/quran_play_part.dart';
import 'package:prayer_times_tv/application/board/cubit/home/parts/slideshow_part.dart';
import 'package:prayer_times_tv/application/board/cubit/home/parts/times_part.dart';
import 'package:prayer_times_tv/application/board/cubit/home/parts/update_part.dart';
import 'package:prayer_times_tv/application/board/cubit/home/parts/weather_part.dart';
import 'package:prayer_times_tv/application/board/use_cases/read_board_use_case.dart';
import 'package:prayer_times_tv/application/daily/use_cases/get_daily_entry_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/exchange_remote_use_case.dart';
import 'package:prayer_times_tv/application/settings/use_cases/read_settings_use_case.dart';
import 'package:prayer_times_tv/application/settings/use_cases/save_settings_use_case.dart';
import 'package:prayer_times_tv/application/telemetry/use_cases/send_ping_use_case.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/board/read_models/board_message_read_model.dart';
import 'package:prayer_times_tv/domain/board/read_models/board_read_model.dart';
import 'package:prayer_times_tv/domain/board/rules/board_clock_rules.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_entry_read_model.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_control_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';

part 'home_state.dart';

/// The home page's state. Its work is split into parts (`parts/`), each with
/// its own job: [ticker] the clock and the app's only timer, [times] the
/// download and the place, [updates] app updates, [photos] the background,
/// [play] the Quran, [look] the settings, [menu] the menu panel, [device] the
/// device under the board, [slideshow] the TV's slides (shown, never saved),
/// [weather] the forecast one of them shows. The parts change the board only through this Cubit
/// ([show], [emitStatus], [emitBoard], [say], [saveAndShow]).
///
/// The [HomeState] changes once a minute ([onSecond]: a new minute refreshes
/// the board, may download the times, look for an update, ask the internet
/// for the time, send the anonymous ping and take paired phones' changes;
/// each keeps its own schedule), or when something happens. The board holds
/// no time, so every board emit bumps `revision`: "HH:MM" froze once while
/// the seconds ran on (a mosque TV showed 17:52 at 18:03, 2026-12-12).
///
/// [start]: the timer, the TV's status, the day's content, a download if one
/// is due, and the Quran when its design is on screen. [background]: another
/// app came to the front: no timer, no sound. [foreground]: in front again (it
/// ends a night rest ([night]); a
/// permission may have been granted meanwhile). [showControls]: mouse or touch: the control bar shows for a while; it
/// stays while the pointer is [overBar].
@injectable
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this._readBoard,
    this._readSettings,
    this._saveSettings,
    this._dailyEntry,
    this._ping,
    this._exchangeRemote,
    this.ticker,
    this.times,
    this.updates,
    this.photos,
    this.play,
    this.look,
    this.menu,
    this.device,
    this.slideshow,
    this.night,
    this.weather,
  ) : super(
        HomeBoardState(
          board: _readBoard(
            now: BoardClockRules.turkey(DateTime.now()),
            device: DeviceStatusReadModel.unknown,
          ),
          status: const HomeStatus(),
        ),
      ) {
    ticker.attach(this);
    times.attach(this);
    updates.attach(this);
    photos.attach(this);
    play.attach(this);
    look.attach(this);
    menu.attach(this);
    device.attach(this);
    slideshow.attach(this);
    night.attach(this);
    weather.attach(this);
  }

  static const Duration _designNameFor = Duration(seconds: 4);
  static const Duration _controlsFor = Duration(seconds: 8);

  final ReadBoardUseCase _readBoard;
  final ReadSettingsUseCase _readSettings;
  final SaveSettingsUseCase _saveSettings;
  final GetDailyEntryUseCase _dailyEntry;
  final SendPingUseCase _ping;
  final ExchangeRemoteUseCase _exchangeRemote;
  final ClockPart ticker;
  final TimesPart times;
  final UpdatePart updates;
  final PhotosPart photos;
  final QuranPlayPart play;
  final LookPart look;
  final MenuPart menu;
  final DevicePart device;
  final SlideshowPart slideshow;
  final NightPart night;
  final WeatherPart weather;
  DateTime? _designNameUntil;
  DateTime? _controlsUntil;
  bool _overBar = false;
  (DateTime, BoardLanguageEnum)? _dailyFor;

  ValueNotifier<DateTime> get clock => ticker.clock;

  QuranSessionInterface? get quran => play.session;

  DateTime get now => clock.value;

  BoardSettingsReadModel get settings => _readSettings();

  Future<void> start() async {
    if (device.usesPointer) _controlsUntil = now.add(_controlsFor);
    play.start();
    emitStatus(state.status.copyWith(controlsShown: _controlsUntil != null));
    unawaited(photos.showKept());
    ticker.start();
    night.used();
    await refreshBoard();
    unawaited(device.refresh());
    unawaited(times.maybeSync());
    unawaited(play.onScreen(restart: false));
  }

  void background() {
    ticker.stop();
    unawaited(play.send(QuranControlEnum.pause));
  }

  void foreground() {
    night.used(at: ticker.read());
    unawaited(play.send(QuranControlEnum.resume));
    syncClock();
    unawaited(device.refresh());
  }

  void syncClock() => ticker.sync();

  void onSecond(DateTime prev, DateTime at) {
    final bool nameGone =
        _designNameUntil != null && at.isAfter(_designNameUntil!);
    if (nameGone) _designNameUntil = null;
    final bool barGone =
        _controlsUntil != null && !_overBar && at.isAfter(_controlsUntil!);
    if (barGone) _controlsUntil = null;
    if (nameGone || barGone) {
      emitStatus(
        state.status.copyWith(
          designNameShown: _designNameUntil != null,
          controlsShown: _controlsUntil != null,
        ),
      );
    }
    if (!night.isResting && slideshow.tick(prev, at)) emitBoard();
    if (!night.isResting) unawaited(weather.maybeSync(at));
    if (_exchangeRemote.due(at)) {
      unawaited(
        _exchangeRemote(apply: look.applyRemote, shows: () => settings),
      );
    }
    if (at.minute == prev.minute &&
        at.hour == prev.hour &&
        at.day == prev.day) {
      return;
    }
    night.check(at);
    if (night.isResting) {
      unawaited(updates.maybeCheck());
      return;
    }
    unawaited(refreshBoard());
    unawaited(times.maybeSync());
    unawaited(updates.maybeCheck());
    unawaited(ticker.checkNetworkTime());
    unawaited(_ping(version: state.board.device.version));
  }

  void emitStatus(HomeStatus status) {
    if (!isClosed) emit(state.withStatus(status));
  }

  void refreshView() {
    if (isClosed) return;
    emit(
      state
          .withBoard(
            state.board.copyWith(settings: slideshow.apply(_readSettings())),
          )
          .withStatus(
            state.status.copyWith(
              revision: state.status.revision + ValueConstants.one,
            ),
          ),
    );
  }

  void emitBoard({BoardSettingsReadModel? settings}) {
    if (isClosed) return;
    emit(
      state
          .withBoard(
            _readBoard(
              now: now,
              device: state.board.device,
              daily: state.board.daily,
            ).copyWith(settings: slideshow.apply(settings ?? _readSettings())),
          )
          .withStatus(
            state.status.copyWith(
              revision: state.status.revision + ValueConstants.one,
            ),
          ),
    );
  }

  void saveAndShow(BoardSettingsReadModel next) {
    _saveSettings(next);
    emitBoard(settings: next);
  }

  void showDesignName(bool shown) {
    _designNameUntil = shown ? now.add(_designNameFor) : null;
    emitStatus(state.status.copyWith(designNameShown: shown));
  }

  Future<void> refreshBoard() async {
    emitBoard();
    final DateTime day = DateTime(now.year, now.month, now.day);
    final BoardLanguageEnum language = settings.language;
    if (_dailyFor == (day, language)) return;
    _dailyFor = (day, language);
    final DailyEntryReadModel? daily = await _dailyEntry(
      now: now,
      language: language,
    );
    if (isClosed || _dailyFor != (day, language)) return;
    emit(state.withBoard(state.board.copyWith(daily: daily)));
  }

  void show(HomeState next) {
    if (!isClosed) emit(next);
  }

  void say(BoardMessageReadModel message) => menu.say(message);

  void showMenu(BoardMenuEnum m, {int? ayahSurah, bool keepMessage = true}) =>
      menu.show(m, ayahSurah: ayahSurah, keepMessage: keepMessage);

  void closeMenu() => menu.close();

  void askDelete(String? reciterId) => menu.askDelete(reciterId);

  void hideDesignName() => _designNameUntil = null;

  void showControls() {
    _controlsUntil = now.add(_controlsFor);
    if (!state.status.controlsShown) {
      emitStatus(state.status.copyWith(controlsShown: true));
    }
  }

  set overBar(bool value) => _overBar = value;

  @override
  Future<void> close() async {
    ticker.dispose();
    await play.dispose();
    photos.dispose();
    device.link.dispose();
    night.dispose();
    look.toFront.dispose();
    return super.close();
  }
}
