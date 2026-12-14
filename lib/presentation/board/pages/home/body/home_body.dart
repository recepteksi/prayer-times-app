import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_images_read_model.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/board/rules/board_clock_rules.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_control_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/quran/read_models/voice_state_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/android_texts.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/quran_title_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/touch_wording.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/use_board_language.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/sky_palette.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/backdrop_of.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/design_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/fitted_canvas.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/photo_backdrop.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/quran_board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/sky_layer.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/home_menu_items.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/menu_panel.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/clock_warning.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/control_bar.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/corner_button.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/design_name_pill.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/footer_notice.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_menu_sheet.dart';
import 'package:quran_sync/quran_sync.dart';

/// The board on its fixed 1280×720 canvas, scaled to the screen with tight
/// constraints (so a browser wider than 1280 scales it up too, not only the
/// TV down), inside the chosen margin; the overlays on top; and the remote.
/// On a phone or tablet (not a TV) it is an ordinary mobile app: the board
/// sits between the system bars instead of the margin, and Back (menu
/// closed) leaves the app. Used by touch (also a phone browser), the
/// remote's keys become what mobile apps use: settings and Quran-menu icons
/// at the top (OK), swiping the board with dots below (◂ ▸), a ⏮ ⏯ ⏭ bar on
/// the Kur'an tab (▲ / media keys), "Vakitler" and "Kur'an" bottom tabs
/// (▲ ▼ / channel ±), and texts in touch wording ([TouchWording]). Its
/// menus and pickers are a bottom sheet at the screen's own size
/// ([PhoneMenuSheet]): a tap outside or a swipe down closes it, ← and the
/// phone's Back go one level up (`_parentOf`; at the top they close).
/// Sideways, the system bars hide (`_syncSystemBars`; a swipe from the edge
/// brings them back) so the board gets the whole screen; a TV is always full
/// screen. The bars' state starts unset, so the first build applies it even
/// when `main` guessed wrong (a phone taken for a TV hid its bars and left a
/// black strip at the top). TVs,
/// Macs and desktop/TV browsers keep the panel. A browser on a phone is
/// touch too (the web reports `tv`, so it is checked apart). What the device
/// reports is not trusted alone: a finger on the screen (`_fingerSeen`) also
/// switches to touch, except in the Mac/desktop app — some phones call
/// themselves a TV, and phone browsers in "desktop site" mode pass for a
/// computer. A TV's remote and mouse never send a finger touch.
///
/// Keys: OK opens the settings (on a Quran design, the Quran menu); ◂ ▸ the
/// design; ▲ ▼ on a times screen, or channel ± anywhere, the other mode; on a
/// Quran screen ▲ / play-pause, ▼ the ayah again, ⏮ ⏭ the ayah back / on.
/// In a menu the rows move by hand (`_moveInMenu`, `_moveAcross`) — the
/// default directional traversal lost the focus on the real TV — and the
/// focus goes back where it came from when a sub-menu or picker closes.
///
/// The board subtree is keyed by the colour theme, so a theme change rebuilds
/// it (painters included) once while the menu keeps its focus. When another
/// app comes to the front the cubit stops the timer and the sound.
class HomeBody extends StatefulWidget {
  const HomeBody({required this.state, super.key});

  final HomeState state;

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> with WidgetsBindingObserver {
  static const int _maxMenuRows = 24;
  static const int _settingsColumns = 2;

  final FocusNode _root = FocusNode();
  final List<FocusNode> _rows = List<FocusNode>.generate(
    _maxMenuRows,
    (_) => FocusNode(),
  );
  HomeMenuItems? _items;
  bool? _barsHidden;
  bool _fingerSeen = false;

  HomeCubit get _cubit => context.read<HomeCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _root.dispose();
    for (final FocusNode n in _rows) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _cubit.foreground();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _cubit.background();
    } else {
      _cubit.syncClock();
    }
  }

  @override
  void didUpdateWidget(HomeBody old) {
    super.didUpdateWidget(old);
    final HomeState prev = old.state;
    final HomeState next = widget.state;
    if (prev.board.settings.language != next.board.settings.language) {
      useBoardLanguage(next.board.settings.language);
      _cubit.sendDeviceTexts(androidTexts());
    }
    final BoardMenuEnum? was = prev is HomeMenuState ? prev.menu : null;
    final BoardMenuEnum? now = next is HomeMenuState ? next.menu : null;
    if (was == now) return;
    if (now == null) {
      _root.requestFocus();
      return;
    }
    if (_isPicker(now) || TouchWording.on) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final HomeMenuItems? items = _items;
      final int row = switch ((was, now)) {
        (_, BoardMenuEnum.readers || BoardMenuEnum.voices) =>
          items?.chosenReciterRow ?? ValueConstants.zero,
        (BoardMenuEnum.reading || BoardMenuEnum.ayah, BoardMenuEnum.quran) =>
          items?.readingRow ?? ValueConstants.zero,
        (BoardMenuEnum.place, BoardMenuEnum.settings) =>
          items?.locationRow ?? ValueConstants.zero,
        (BoardMenuEnum.background, BoardMenuEnum.settings) =>
          items?.backgroundRow ?? ValueConstants.zero,
        _ => ValueConstants.zero,
      };
      if (row < _rows.length) _rows[row].requestFocus();
    });
  }

  bool _isSelect(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.select ||
      k == LogicalKeyboardKey.enter ||
      k == LogicalKeyboardKey.contextMenu ||
      k == LogicalKeyboardKey.gameButtonA;

  bool _isBack(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.goBack || k == LogicalKeyboardKey.escape;

  QuranControlEnum? _quranControl(LogicalKeyboardKey k) => switch (k) {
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

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final HomeCubit cubit = _cubit;
    cubit.gesture();
    final LogicalKeyboardKey k = e.logicalKey;
    final HomeState state = widget.state;
    final bool quranDesign = state.board.settings.design.isQuran;
    if (state is HomeMenuState) return _menuKey(state, k);
    final QuranControlEnum? control = _quranControl(k);
    if (quranDesign &&
        control != null &&
        (cubit.quran?.player.isActive ?? false)) {
      cubit.controlQuran(control);
      return KeyEventResult.handled;
    }
    if (cubit.quran != null &&
        (k == LogicalKeyboardKey.channelUp ||
            k == LogicalKeyboardKey.channelDown ||
            (!quranDesign &&
                (k == LogicalKeyboardKey.arrowUp ||
                    k == LogicalKeyboardKey.arrowDown)))) {
      cubit.switchMode();
      return KeyEventResult.handled;
    }
    if (_isSelect(k)) {
      cubit.openMenu(quranMenu: quranDesign);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowRight ||
        k == LogicalKeyboardKey.arrowLeft) {
      cubit.switchDesign(
        k == LogicalKeyboardKey.arrowRight
            ? ValueConstants.one
            : ValueConstants.minusOne,
      );
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  bool _isPicker(BoardMenuEnum menu) => switch (menu) {
    BoardMenuEnum.place ||
    BoardMenuEnum.reading ||
    BoardMenuEnum.ayah ||
    BoardMenuEnum.background => true,
    BoardMenuEnum.settings ||
    BoardMenuEnum.quran ||
    BoardMenuEnum.readers ||
    BoardMenuEnum.voices => false,
  };

  BoardMenuEnum? _parentOf(BoardMenuEnum menu) => switch (menu) {
    BoardMenuEnum.place || BoardMenuEnum.background => BoardMenuEnum.settings,
    BoardMenuEnum.ayah => BoardMenuEnum.reading,
    BoardMenuEnum.reading ||
    BoardMenuEnum.readers ||
    BoardMenuEnum.voices => BoardMenuEnum.quran,
    BoardMenuEnum.settings || BoardMenuEnum.quran => null,
  };

  void _back(BoardMenuEnum menu) {
    final BoardMenuEnum? parent = _parentOf(menu);
    if (parent == null) {
      _cubit.closeMenu();
    } else {
      _cubit.showMenu(parent);
    }
  }

  KeyEventResult _menuKey(HomeMenuState state, LogicalKeyboardKey k) {
    if (_isPicker(state.menu)) {
      if (_isBack(k)) {
        _back(state.menu);
      }
      return k == LogicalKeyboardKey.select || k == LogicalKeyboardKey.enter
          ? KeyEventResult.ignored
          : KeyEventResult.handled;
    }
    if (_isBack(k)) {
      _cubit.closeMenu();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.arrowUp) {
      _moveInMenu(
        k == LogicalKeyboardKey.arrowDown
            ? ValueConstants.one
            : ValueConstants.minusOne,
      );
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowLeft ||
        k == LogicalKeyboardKey.arrowRight) {
      _moveAcross(
        k == LogicalKeyboardKey.arrowRight
            ? ValueConstants.one
            : ValueConstants.minusOne,
        state,
      );
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  int get _rowCount => _items?.rows.length ?? ValueConstants.zero;

  bool get _portrait {
    final Size size = MediaQuery.sizeOf(context);
    return size.height > size.width;
  }

  int _columns(HomeMenuState s) =>
      s.menu == BoardMenuEnum.settings && !_portrait
      ? _settingsColumns
      : ValueConstants.one;

  void _moveInMenu(int step) {
    if (_rowCount == ValueConstants.zero) return;
    final int i = _rows.indexWhere((FocusNode n) => n.hasFocus);
    _rows[i < ValueConstants.zero || i >= _rowCount
            ? ValueConstants.zero
            : (i + step) % _rowCount]
        .requestFocus();
  }

  void _moveAcross(int step, HomeMenuState s) {
    final int i = _rows.indexWhere((FocusNode n) => n.hasFocus);
    if (i < ValueConstants.zero || i >= _rowCount) return;
    final int perColumn =
        (_rowCount + _columns(s) - ValueConstants.one) ~/ _columns(s);
    final int j = i + step * perColumn;
    if (j >= ValueConstants.zero && j < _rowCount) _rows[j].requestFocus();
  }

  String? _downloadHint(QuranSessionInterface q) {
    final Reciter? r = q.reciter;
    if (r == null || !q.voices.supported) return null;
    final VoiceStateReadModel st = q.voices.stateOf(r.id);
    if (st.bundled || st.complete || st.downloading) return null;
    return (TouchWording.on
        ? strings.quranOfferDownloadTouch
        : strings.quranOfferDownload)(
      r.downloads.every((Clip c) => c.bytes != null)
          ? HomeMenuItems.mb(
              r.downloads.fold(
                ValueConstants.zero,
                (int a, Clip c) => a + c.bytes!,
              ),
            )
          : CharConstants.empty,
    );
  }

  void _syncSystemBars({required bool hide}) {
    if (hide == _barsHidden) return;
    _barsHidden = hide;
    SystemChrome.setEnabledSystemUIMode(
      hide ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  @override
  Widget build(BuildContext context) {
    final HomeCubit cubit = _cubit;
    final HomeState state = widget.state;
    final BoardSettingsReadModel s = state.board.settings;
    final QuranSessionInterface? q = cubit.quran;
    final BackgroundImagesReadModel? photo = cubit.photo.value;
    AppPalette.apply(s.colors, photo: photo != null);
    final SkyPalette sky = SkyPalette.of(state.board.schedule.phase);
    final ({double horizonY, double mosqueScale}) backdrop = backdropOf(
      s.design,
      portrait: _portrait,
    );
    final bool desktopApp = !cubit.isWeb && cubit.usesPointer;
    final bool reportedTouch =
        (!state.board.device.tv || cubit.isWeb) && !cubit.usesPointer;
    final bool touch = !desktopApp && (reportedTouch || _fingerSeen);
    final Board board = Board(
      now: cubit.clock.value,
      clock: cubit.clock,
      today: state.board.today,
      schedule: state.board.schedule,
      place: state.board.place.label,
      daily: state.board.daily,
      fajrPrayer: state.board.fajrPrayer,
      quran: q == null
          ? null
          : QuranBoard(
              text: q.text,
              player: q.player,
              lang: q.lang,
              reciter: q.playingReciter?.name(q.lang) ?? CharConstants.empty,
              titleOf: (int i) => quranTitleCopy(q.titleOf(i)),
              fontFamily: s.font.family,
              downloadHint: _downloadHint(q),
              header: !touch && !desktopApp,
              textScale: s.quranTextScale.factor,
              arabicScale: s.quranArabicScale.factor,
            ),
    );
    final HomeMenuState? menu = state is HomeMenuState ? state : null;
    final bool portrait = _portrait;
    final bool mobile = !cubit.isWeb && touch;
    final bool quranMode = s.design.isQuran;
    final bool quranScreen = quranMode && (q?.player.isActive ?? false);
    TouchWording.on = touch;
    _syncSystemBars(hide: !touch || !portrait);
    _items = menu == null ? null : HomeMenuItems(menu, cubit);
    final Size canvas = portrait
        ? const Size(AppSizes.portraitWidth, AppSizes.portraitHeight)
        : const Size(AppSizes.canvasWidth, AppSizes.canvasHeight);
    final Widget skyLayer = SkyLayer(
      palette: sky,
      horizonY: backdrop.horizonY,
      mosqueScale: backdrop.mosqueScale,
      baseHeight: canvas.height,
      fadeKey: (state.board.schedule.phase, backdrop, s.colors),
    );
    final Widget fitted = FittedCanvas(
      base: canvas,
      stretch: touch && !portrait,
      child: SizedBox.expand(
        child: Stack(
          children: <Widget>[
            if (!touch && photo == null) Positioned.fill(child: skyLayer),
            Positioned.fill(
              child: KeyedSubtree(
                key: ValueKey<Object>(s.colors),
                child: Stack(
                  children: <Widget>[
                    ...designLayout(s.design, board, portrait: portrait),
                    FooterNotice(state: state, quran: q),
                  ],
                ),
              ),
            ),
            if (state.status.designNameShown)
              DesignNamePill(design: s.design, withModes: q != null && !touch),
            if (cubit.clock.value.year < BoardClockRules.firstValidYear)
              const ClockWarning(),
            if (state.status.controlsShown && menu == null && !touch)
              ControlBar(
                cubit: cubit,
                quranScreen: quranScreen,
                onSettings: cubit.openMenu,
                onQuranMenu: () => cubit.openMenu(quranMenu: true),
              ),
            if (!state.status.controlsShown &&
                menu == null &&
                cubit.usesPointer)
              CornerButton(onTap: cubit.showControls),
            if (menu != null && !touch)
              MenuPanel(
                state: menu,
                cubit: cubit,
                items: _items!,
                nodes: _rows,
                columns: _columns(menu),
                portrait: portrait,
              ),
          ],
        ),
      ),
    );
    return PopScope(
      canPop: mobile && menu == null,
      onPopInvokedWithResult: (_, _) {
        if (menu == null) return;
        if (touch) {
          _back(menu.menu);
        } else {
          cubit.closeMenu();
        }
      },
      child: Listener(
        onPointerDown: (PointerDownEvent e) {
          if (e.kind == PointerDeviceKind.touch && !_fingerSeen) {
            setState(() => _fingerSeen = true);
          }
          cubit.gesture();
          if (!touch) cubit.showControls();
        },
        onPointerHover: (_) => cubit.showControls(),
        child: Focus(
          focusNode: _root,
          autofocus: true,
          onKeyEvent: _onKey,
          child: Material(
            color: photo == null ? sky.top : AppPalette.background,
            textStyle: TextStyle(
              color: AppPalette.ink,
              fontFamily: s.font.family,
              decoration: TextDecoration.none,
            ),
            child: touch
                ? Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: photo == null ? skyLayer : PhotoBackdrop(photo),
                      ),
                      SafeArea(
                        child: PhoneLayout(
                          cubit: cubit,
                          board: fitted,
                          design: s.design,
                          menuOpen: menu != null,
                          portrait: portrait,
                          player: quranScreen ? q?.player : null,
                        ),
                      ),
                      if (menu != null)
                        Positioned.fill(
                          child: PhoneMenuSheet(
                            state: menu,
                            cubit: cubit,
                            items: _items!,
                            onBack: _parentOf(menu.menu) == null
                                ? null
                                : () => _back(menu.menu),
                          ),
                        ),
                    ],
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      if (photo != null) PhotoBackdrop(photo),
                      LayoutBuilder(
                        builder: (BuildContext context, BoxConstraints c) =>
                            Padding(
                              padding: mobile
                                  ? MediaQuery.viewPaddingOf(context)
                                  : EdgeInsets.symmetric(
                                      horizontal:
                                          c.maxWidth * s.margin.fraction,
                                      vertical: c.maxHeight * s.margin.fraction,
                                    ),
                              child: fitted,
                            ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
