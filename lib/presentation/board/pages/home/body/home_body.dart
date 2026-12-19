import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_images_read_model.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/board/enums/board_page_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/android_texts.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/touch_wording.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/use_board_language.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/sky_palette.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/backdrop/backdrop_of.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/backdrop/sky_layer.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/frame/board_frame.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/frame/board_stage.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/frame/home_board_model.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/frame/home_keys.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/frame/night_rest_view.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/board_page_routes.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/home_menu_items.dart';
import 'package:prayer_times_tv/presentation/remote/pages/tvs/tvs_page.dart';

/// The board on its fixed 1280×720 canvas, scaled to the screen with tight
/// constraints (so a browser wider than 1280 scales it up too, not only the
/// TV down), inside the chosen margin; the overlays on top; and the remote.
/// On a phone or tablet (not a TV) it is an ordinary mobile app: the board
/// sits between the system bars instead of the margin, and Back (menu
/// closed) leaves the app. Used by touch (also a phone browser), the
/// remote's keys become what mobile apps use: settings and Quran-menu icons
/// at the top (OK), swiping the board with dots below (◂ ▸), a ⏮ ⏯ ⏭ bar on
/// the Kur'an tab (▲ / media keys), "Vakitler" and "Kur'an" bottom tabs
/// (a tap; no key), and texts in touch wording ([TouchWording]). Its
/// menus and pickers are a bottom sheet at the screen's own size
/// (`PhoneMenuSheet`): a tap outside or a swipe down closes it, ← and the
/// phone's Back go one level up (`BoardMenuEnum.parent`; at the top they close).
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
/// Keys: [HomeKeys]; the board itself: [BoardStage] inside [BoardFrame].
///
/// A TV's pairing link that opened the app (its QR, scanned with the phone's
/// camera) opens the phone's TV list with it. When another app comes to the front the cubit stops the timer and the
/// sound.
class HomeBody extends StatefulWidget {
  const HomeBody({required this.state, super.key});

  final HomeState state;

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> with WidgetsBindingObserver {
  final FocusNode _root = FocusNode();
  late final HomeKeys _keys = HomeKeys(
    cubit: () => _cubit,
    state: () => widget.state,
    items: () => _items,
    portrait: () => _portrait,
  );
  HomeMenuItems? _items;
  bool? _barsHidden;
  bool _fingerSeen = false;

  HomeCubit get _cubit => context.read<HomeCubit>();

  bool get _portrait {
    final Size size = MediaQuery.sizeOf(context);
    return size.height > size.width;
  }

  late final ValueNotifier<String?> _link = _cubit.device.link;
  late final ValueNotifier<int> _front = _cubit.look.toFront;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _link.addListener(_openLink);
    _front.addListener(_toFront);
  }

  @override
  void dispose() {
    _link.removeListener(_openLink);
    _front.removeListener(_toFront);
    WidgetsBinding.instance.removeObserver(this);
    _root.dispose();
    _keys.dispose();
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
      _cubit.device.sendTexts(androidTexts());
    }
    final BoardMenuEnum? was = prev is HomeMenuState ? prev.menu : null;
    final BoardMenuEnum? now = next is HomeMenuState ? next.menu : null;
    if (was == now) return;
    if (now == null) return _root.requestFocus();
    _keys.restoreFocus(was, now);
  }

  Future<void> _openPage(BoardPageEnum page) async {
    _cubit.closeMenu();
    await BoardPageRoutes.open(context, page, _cubit.clock);
    if (mounted) _cubit.look.switchDesign(ValueConstants.zero);
  }

  void _toFront() {
    if (!mounted) return;
    Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
  }

  void _openLink() {
    final String? link = _link.value;
    if (link == null || !mounted) return;
    _link.value = null;
    _cubit.closeMenu();
    TvsPage.open(context, link: link);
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
    final BackgroundImagesReadModel? photo = cubit.photos.photo.value;
    AppPalette.apply(s.colors, photo: photo != null);
    final SkyPalette sky = SkyPalette.of(state.board.schedule.phase);
    final bool web = cubit.device.isWeb;
    final bool desktopApp = !web && cubit.device.usesPointer;
    final bool reportedTouch =
        (!state.board.device.tv || web) && !cubit.device.usesPointer;
    final bool touch = !desktopApp && (reportedTouch || _fingerSeen);
    final bool portrait = _portrait;
    final ({double horizonY, double mosqueScale}) backdrop = backdropOf(
      s.design,
      portrait: portrait,
      upright: touch && portrait ? MediaQuery.sizeOf(context) : null,
      inset: MediaQuery.viewPaddingOf(context).bottom,
    );
    final HomeMenuState? menu = state is HomeMenuState ? state : null;
    final bool quranScreen =
        s.design.isQuran && (cubit.quran?.player.isActive ?? false);
    TouchWording.on = touch;
    _syncSystemBars(hide: !touch || !portrait);
    _items = menu == null ? null : HomeMenuItems(menu, cubit, _openPage);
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
    final Widget stage = BoardStage(
      cubit: cubit,
      state: state,
      board: HomeBoardModel.of(cubit, state, header: !touch && !desktopApp),
      canvas: canvas,
      sky: !touch && photo == null ? skyLayer : null,
      keys: _keys,
      items: _items,
      touch: touch,
      portrait: portrait,
      quranScreen: quranScreen,
    );
    return PopScope(
      canPop: !web && touch && menu == null,
      onPopInvokedWithResult: (_, _) {
        if (menu == null) return;
        touch ? _keys.back(menu.menu) : cubit.closeMenu();
      },
      child: Listener(
        onPointerDown: (PointerDownEvent e) {
          if (e.kind == PointerDeviceKind.touch && !_fingerSeen) {
            setState(() => _fingerSeen = true);
          }
          cubit.night.used();
          cubit.play.gesture();
          if (!touch) cubit.showControls();
        },
        onPointerHover: (_) => cubit.showControls(),
        child: Focus(
          focusNode: _root,
          autofocus: true,
          onKeyEvent: _keys.onKey,
          child: ValueListenableBuilder<DateTime?>(
            valueListenable: cubit.night.resting,
            builder: (BuildContext _, DateTime? wake, Widget? board) =>
                wake == null ? board! : NightRestView(wake: wake),
            child: Material(
              color: photo == null ? sky.top : AppPalette.background,
              textStyle: TextStyle(
                color: AppPalette.ink,
                fontFamily: s.font.family,
                decoration: TextDecoration.none,
              ),
              child: BoardFrame(
                cubit: cubit,
                state: state,
                stage: stage,
                sky: skyLayer,
                photo: photo,
                keys: _keys,
                items: _items,
                touch: touch,
                mobile: !web && touch,
                portrait: portrait,
                quranScreen: quranScreen,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
