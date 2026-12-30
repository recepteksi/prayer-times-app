import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_control_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/touch_wording.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/home_menu_items.dart';

/// The remote on the board. OK opens the settings (on a Quran design, the
/// Quran menu); ◂ ▸ the design within the mode; the mode changes only in the
/// menus (owner 2026-12-14: no ▲ ▼ or channel ± for it); on a Quran screen ▲ /
/// play-pause, ▼ the ayah again, ⏮ ⏭ the ayah back / on. In a menu the rows
/// move by hand ([_moveInMenu], [_moveAcross]) — the default directional
/// traversal lost the focus on the real TV — and [restoreFocus] puts the
/// focus back where it came from when a sub-menu or picker closes. [back]:
/// one menu level up (at the top the menu closes). [popped]: one press of a
/// remote's Back is a key and "go back" up to Android 16 (on 14 just after the
/// key is up again: [_samePress]), only "go back" on 17. Alone it goes the way
/// of the key, so whatever has the focus answers it as before; with the key it
/// is not counted again.
class HomeKeys {
  HomeKeys({
    required this.cubit,
    required this.state,
    required this.items,
    required this.portrait,
  }) {
    HardwareKeyboard.instance.addHandler(_noteBack);
  }

  static const int _maxMenuRows = 28;
  static const int _wideColumns = 2;
  static const Duration _samePress = Duration(milliseconds: 300);

  final HomeCubit Function() cubit;
  final HomeState Function() state;
  final HomeMenuItems? Function() items;
  final bool Function() portrait;
  final List<FocusNode> rows = List<FocusNode>.generate(
    _maxMenuRows,
    (_) => FocusNode(),
  );

  final Stopwatch _sinceBack = Stopwatch();

  int get _rowCount => items()?.rows.length ?? ValueConstants.zero;

  int columns(HomeMenuState s) =>
      s.menu.wide && !portrait() ? _wideColumns : ValueConstants.one;

  static bool _isSelect(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.select ||
      k == LogicalKeyboardKey.enter ||
      k == LogicalKeyboardKey.contextMenu ||
      k == LogicalKeyboardKey.gameButtonA;

  static bool _isBack(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.goBack || k == LogicalKeyboardKey.escape;

  bool _noteBack(KeyEvent e) {
    if (_isBack(e.logicalKey)) {
      _sinceBack
        ..reset()
        ..start();
    }
    return false;
  }

  static QuranControlEnum? _quranControl(LogicalKeyboardKey k) => switch (k) {
    LogicalKeyboardKey.arrowUp ||
    LogicalKeyboardKey.mediaPlayPause ||
    LogicalKeyboardKey.mediaPlay ||
    LogicalKeyboardKey.mediaPause => QuranControlEnum.togglePause,
    LogicalKeyboardKey.arrowDown => QuranControlEnum.replayAyah,
    LogicalKeyboardKey.mediaTrackPrevious ||
    LogicalKeyboardKey.mediaRewind => QuranControlEnum.previousAyah,
    LogicalKeyboardKey.mediaTrackNext ||
    LogicalKeyboardKey.mediaFastForward => QuranControlEnum.nextAyah,
    _ => null,
  };

  static int _step(LogicalKeyboardKey k, LogicalKeyboardKey forward) =>
      k == forward ? ValueConstants.one : ValueConstants.minusOne;

  KeyEventResult onKey(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final HomeCubit c = cubit();
    final bool resting = c.night.isResting;
    c.night.used();
    if (resting) return KeyEventResult.handled;
    c.play.gesture();
    final LogicalKeyboardKey k = e.logicalKey;
    final HomeState s = state();
    final bool quranDesign = s.board.settings.design.isQuran;
    if (s is HomeMenuState) return _menuKey(s, k);
    final QuranControlEnum? control = _quranControl(k);
    if (quranDesign && control != null && (c.quran?.player.isActive ?? false)) {
      c.play.control(control);
      return KeyEventResult.handled;
    }
    if (_isSelect(k)) {
      c.menu.open(quranMenu: quranDesign);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowRight ||
        k == LogicalKeyboardKey.arrowLeft) {
      c.look.switchDesign(_step(k, LogicalKeyboardKey.arrowRight));
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void popped({required bool touch}) {
    final HomeCubit c = cubit();
    final bool resting = c.night.isResting;
    c.night.used();
    if (resting) return;
    final HomeState s = state();
    if (s is! HomeMenuState) return;
    if (touch) return back(s.menu);
    if (HardwareKeyboard.instance.logicalKeysPressed.any(_isBack)) return;
    if (_sinceBack.isRunning && _sinceBack.elapsed < _samePress) return;
    const KeyEvent key = KeyDownEvent(
      physicalKey: PhysicalKeyboardKey.browserBack,
      logicalKey: LogicalKeyboardKey.goBack,
      timeStamp: Duration.zero,
    );
    for (FocusNode? n = primaryFocus; n != null; n = n.parent) {
      final KeyEventResult? answer = n.onKeyEvent?.call(n, key);
      if (answer == KeyEventResult.handled) return;
    }
    c.closeMenu();
  }

  void back(BoardMenuEnum menu) {
    final BoardMenuEnum? parent = menu.parent;
    if (parent == null) {
      cubit().closeMenu();
    } else {
      cubit().showMenu(parent);
    }
  }

  KeyEventResult _menuKey(HomeMenuState s, LogicalKeyboardKey k) {
    if (s.menu.picker) {
      if (_isBack(k)) back(s.menu);
      return k == LogicalKeyboardKey.select || k == LogicalKeyboardKey.enter
          ? KeyEventResult.ignored
          : KeyEventResult.handled;
    }
    if (_isBack(k)) {
      cubit().closeMenu();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.arrowUp) {
      _moveInMenu(_step(k, LogicalKeyboardKey.arrowDown));
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowLeft ||
        k == LogicalKeyboardKey.arrowRight) {
      _moveAcross(_step(k, LogicalKeyboardKey.arrowRight), s);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _moveInMenu(int step) {
    if (_rowCount == ValueConstants.zero) return;
    final int i = rows.indexWhere((FocusNode n) => n.hasFocus);
    rows[i < ValueConstants.zero || i >= _rowCount
            ? ValueConstants.zero
            : (i + step) % _rowCount]
        .requestFocus();
  }

  void _moveAcross(int step, HomeMenuState s) {
    final int i = rows.indexWhere((FocusNode n) => n.hasFocus);
    if (i < ValueConstants.zero || i >= _rowCount) return;
    final int perColumn =
        (_rowCount + columns(s) - ValueConstants.one) ~/ columns(s);
    final int j = i + step * perColumn;
    if (j >= ValueConstants.zero && j < _rowCount) rows[j].requestFocus();
  }

  void restoreFocus(BoardMenuEnum? was, BoardMenuEnum now) {
    if (now.picker || TouchWording.on) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final HomeMenuItems? it = items();
      final int row = switch ((was, now)) {
        (_, BoardMenuEnum.readers || BoardMenuEnum.voices) =>
          it?.chosenReciterRow ?? ValueConstants.zero,
        (BoardMenuEnum.reading || BoardMenuEnum.ayah, BoardMenuEnum.quran) =>
          it?.readingRow ?? ValueConstants.zero,
        (BoardMenuEnum.place, BoardMenuEnum.settings) =>
          it?.locationRow ?? ValueConstants.zero,
        (BoardMenuEnum.background, BoardMenuEnum.settings) =>
          it?.backgroundRow ?? ValueConstants.zero,
        _ => ValueConstants.zero,
      };
      if (row < rows.length) rows[row].requestFocus();
    });
  }

  void dispose() {
    HardwareKeyboard.instance.removeHandler(_noteBack);
    for (final FocusNode n in rows) {
      n.dispose();
    }
  }
}
