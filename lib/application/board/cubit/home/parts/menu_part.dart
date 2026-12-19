import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/board/read_models/board_message_read_model.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_control_enum.dart';

/// The menu panel over the board. [open]: OK on the board: the settings, or
/// on a Quran design the Quran menu. [show]: `menu` in the panel already
/// shown, keeping the message unless `keepMessage` is false. [say]: the line
/// under the menu after an action. [askDelete]: a voice's delete was pressed
/// once; the next press deletes. [close]: back to the board; a reading paused
/// by the menu goes on.
@injectable
class MenuPart {
  MenuPart();

  late final HomeCubit _home;

  void attach(HomeCubit home) => _home = home;

  void open({bool quranMenu = false}) {
    _home.hideDesignName();
    _home.show(
      HomeMenuState(
        board: _home.state.board,
        status: _home.state.status.copyWith(
          designNameShown: false,
          fullScreen: _home.device.fullScreen,
        ),
        menu: quranMenu && _home.quran != null
            ? BoardMenuEnum.quran
            : BoardMenuEnum.settings,
      ),
    );
    unawaited(_home.device.refresh());
  }

  void show(BoardMenuEnum menu, {int? ayahSurah, bool keepMessage = true}) {
    final HomeState s = _home.state;
    _home.show(
      HomeMenuState(
        board: s.board,
        status: s.status,
        menu: menu,
        message: keepMessage && s is HomeMenuState ? s.message : null,
        ayahSurah: ayahSurah,
      ),
    );
  }

  void say(BoardMessageReadModel message) {
    final HomeState s = _home.state;
    if (s is! HomeMenuState) return;
    _home.show(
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

  void askDelete(String? reciterId) {
    final HomeState s = _home.state;
    if (s is! HomeMenuState) return;
    _home.show(
      HomeMenuState(
        board: s.board,
        status: s.status,
        menu: s.menu,
        message: s.message,
        confirmDeleteId: reciterId,
      ),
    );
  }

  void close() {
    unawaited(_home.play.send(QuranControlEnum.resume));
    _home.show(
      HomeBoardState(board: _home.state.board, status: _home.state.status),
    );
  }
}
