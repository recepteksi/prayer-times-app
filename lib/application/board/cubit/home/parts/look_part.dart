import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/device/enums/device_action_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_colors_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_font_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/fajr_mode_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_margin_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_map_rules.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_rules.dart';

/// The board's settings, from the menu or a paired phone. [switchDesign]:
/// ◂ ▸: the next or previous design of the current mode; its name shows for a
/// moment (`announce`). While the slideshow runs, ◂ ▸ move through its slides
/// instead (nothing is saved). [switchMode]: Times mode ⇄ Quran mode, back to the
/// design last used there. [cycleFajrMode]: automatic → winter → summer.
/// [cycleLanguage]: the next language (the page sends the Android side its
/// texts in it). [cycleScreenOn]: "keep the screen on" goes on → on with a
/// night rest → night and mid-morning rest → mid-morning rest → off → on
/// (two settings of their own, one row: the phone has a row each; on the web
/// the screen is always held, so the step after the rests is plain on; the rest needs the screen held on to mean
/// anything; one row keeps the TV's menu within the screen). On a TV a rest
/// also opens Android's screen that lets the rest switch the screen off for
/// real (nothing once allowed); no rest gives that power back. [toFront] counts
/// the times a phone sent a new announcement to show: the board puts it on
/// screen by its own state (the phone's copy may be old), closes
/// its menu and any page over it and ends a night rest, so it is on
/// screen at once. [applyRemote]: a phone's change takes the menu's steps: a new
/// place downloads its times, a reciter or photo is fetched, the listening
/// reaches the player, a chosen reading is read; the last rest switched off
/// also takes back the morning alarm.
@injectable
class LookPart {
  LookPart();

  late final HomeCubit _home;
  final ValueNotifier<int> toFront = ValueNotifier<int>(ValueConstants.zero);

  void attach(HomeCubit home) => _home = home;

  BoardSettingsReadModel get _s => _home.settings;

  void switchDesign(int step, {bool announce = true}) {
    if (_home.slideshow.running && _home.slideshow.step(step)) {
      _home.emitBoard();
      return;
    }
    _home.saveAndShow(
      _s.withDesign(SettingsRules.cycle(_s.modeDesigns, _s.design, step)),
    );
    _home.showDesignName(announce);
    unawaited(_home.play.onScreen(restart: false));
  }

  void switchMode() {
    if (_home.quran == null) return;
    _home.saveAndShow(_s.withDesign(_s.lastDesign(quran: !_s.design.isQuran)));
    _home.showDesignName(true);
    unawaited(_home.play.onScreen(restart: false));
  }

  void cycleColors() => _home.saveAndShow(
    _s.copyWith(
      colors: SettingsRules.cycle(
        BoardColorsEnum.values,
        _s.colors,
        ValueConstants.one,
      ),
    ),
  );

  void cycleFont() => _home.saveAndShow(
    _s.copyWith(
      font: SettingsRules.cycle(
        BoardFontEnum.values,
        _s.font,
        ValueConstants.one,
      ),
    ),
  );

  void cycleMargin() => _home.saveAndShow(
    _s.copyWith(
      margin: SettingsRules.cycle(
        ScreenMarginEnum.values,
        _s.margin,
        ValueConstants.one,
      ),
    ),
  );

  void cycleFajrMode() => _home.saveAndShow(
    _s.copyWith(
      fajrMode: SettingsRules.cycle(
        FajrModeEnum.values,
        _s.fajrMode,
        ValueConstants.one,
      ),
    ),
  );

  void cycleLanguage() {
    _home.saveAndShow(
      _s.copyWith(
        language: SettingsRules.cycle(
          BoardLanguageEnum.values,
          _s.language,
          ValueConstants.one,
        ),
      ),
    );
    unawaited(_home.refreshBoard());
  }

  void cycleScreenOn() {
    final bool web = _home.device.isWeb;
    final bool held = web || _home.state.board.device.keepScreenOn;
    final bool n = _s.nightRest;
    final bool m = _s.morningRest;
    final bool night = held && (!n && !m || n && !m);
    final bool morning = held && (n && !m || n && m);
    final bool rest = night || morning;
    _home.saveAndShow(_s.copyWith(nightRest: night, morningRest: morning));
    if (rest) _home.night.used();
    if (_home.state.board.device.tv && !web) {
      unawaited(
        _home.device.action(
          rest
              ? DeviceActionEnum.screenOffAllow
              : DeviceActionEnum.screenOffRelease,
        ),
      );
    }
    if (!rest && !web) {
      unawaited(
        _home.device.action(
          held
              ? DeviceActionEnum.keepScreenOnOff
              : DeviceActionEnum.keepScreenOnOn,
        ),
      );
    }
    _home.night.check(_home.now);
  }

  Future<void> applyRemote(Map<String, Object?> patch) async {
    final BoardSettingsReadModel was = _s;
    final BoardSettingsReadModel to = SettingsMapRules.merge(was, patch);
    final bool news = to.hasAnnouncement && to.announcement != was.announcement;
    final BoardSettingsReadModel shown = SettingsMapRules.merge(
      was,
      SettingsMapRules.plain(patch),
    );
    _home.saveAndShow(
      news ? shown.withAnnouncement(shown.announcement) : shown,
    );
    if (news) {
      _home.night.used();
      _home.closeMenu();
      toFront.value++;
    }
    final bool rested = was.nightRest || was.morningRest;
    if (rested && !to.nightRest && !to.morningRest) {
      unawaited(_home.device.action(DeviceActionEnum.screenOffRelease));
    }
    _home.quran?.applyListening();
    if (to.language != was.language) unawaited(_home.refreshBoard());
    unawaited(_home.play.onScreen(restart: false));
    if (to.place != was.place) {
      await _home.times.changePlace(to.place, menu: false);
    }
    if (to.quranReciter case final String r when r != was.quranReciter) {
      if (!_home.isClosed) await _home.play.chooseReciter(r, backToMenu: false);
    }
    if (patch.containsKey('quranPassage') || patch.containsKey('quranSurah')) {
      if (!_home.isClosed) await _home.play.remoteReading(to);
    }
    if (to.background == was.background || _home.isClosed) return;
    await _home.photos.pick(await _home.photos.find(to.background));
  }
}
