import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/design_dots.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_glass.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_player_bar.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_tab_bar.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_top_bar.dart';
import 'package:quran_sync/quran_sync.dart';

/// Phones and tablets: the touch layout around the scaled [board]. Upright:
/// icons above it, dots and the ⏮ ⏯ ⏭ bar ([player], on a Quran screen)
/// below it, tabs at the bottom. Sideways the board — the times — gets the
/// whole screen and the buttons float over it in glass pills, each design's
/// emptiest spot ([_buttonsAt]: mode, Quran menu, settings; the player on a
/// Quran screen at the top left, over the reader line and its "tap ▶" hint),
/// the dots at the bottom middle. The board keeps [_cornerSafe] off the edges, clear of the
/// screen's rounded corners. A fast sideways swipe on the board steps
/// the design (the remote's ◂ ▸), not while a menu is open.
class PhoneLayout extends StatelessWidget {
  const PhoneLayout({
    required this.cubit,
    required this.board,
    required this.design,
    required this.menuOpen,
    required this.portrait,
    required this.player,
    super.key,
  });

  static const double _swipeSpeed = 250;
  static const Alignment _sidePanelGap = Alignment(1, -0.13);
  static const EdgeInsets _cornerSafe = EdgeInsets.symmetric(
    horizontal: AppSpacing.panelSide,
    vertical: AppSpacing.s,
  );

  final HomeCubit cubit;
  final Widget board;
  final ScreenDesignEnum design;
  final bool menuOpen;
  final bool portrait;
  final QuranPlayer? player;

  static Alignment _buttonsAt(ScreenDesignEnum design) => switch (design) {
    ScreenDesignEnum.classic ||
    ScreenDesignEnum.verse ||
    ScreenDesignEnum.ayah ||
    ScreenDesignEnum.hadith ||
    ScreenDesignEnum.timeline => Alignment.topCenter,
    ScreenDesignEnum.balanced => Alignment.bottomRight,
    ScreenDesignEnum.quranSide => _sidePanelGap,
    ScreenDesignEnum.clock ||
    ScreenDesignEnum.mihrab ||
    ScreenDesignEnum.simple ||
    ScreenDesignEnum.announcement ||
    ScreenDesignEnum.weather ||
    ScreenDesignEnum.quranBand => Alignment.topRight,
  };

  void _swipe(DragEndDetails d) {
    final double v = d.primaryVelocity ?? ValueConstants.zeroDouble;
    if (v.abs() < _swipeSpeed) return;
    cubit.look.switchDesign(
      v < ValueConstants.zeroDouble
          ? ValueConstants.one
          : ValueConstants.minusOne,
    );
  }

  void _switchMode() {
    if (menuOpen) cubit.closeMenu();
    cubit.look.switchMode();
  }

  @override
  Widget build(BuildContext context) {
    final bool quranMode = design.isQuran;
    final bool modes = cubit.quran != null;
    final Widget top = PhoneTopBar(
      onSettings: cubit.menu.open,
      onQuranMenu: quranMode ? () => cubit.menu.open(quranMenu: true) : null,
      onSwitchMode: portrait || !modes ? null : _switchMode,
      quranMode: quranMode,
    );
    final Widget? playerBar = switch (player) {
      final QuranPlayer p => PhonePlayerBar(cubit: cubit, player: p),
      null => null,
    };
    final Widget swipeable = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: menuOpen ? null : _swipe,
      child: Center(child: board),
    );
    final Widget dots = DesignDots(
      design: design,
      onStep: cubit.look.switchDesign,
    );
    if (portrait) {
      return Column(
        children: <Widget>[
          Align(alignment: Alignment.centerRight, child: top),
          Expanded(child: swipeable),
          dots,
          ?playerBar,
          if (modes) PhoneTabBar(quranMode: quranMode, onSwitch: _switchMode),
        ],
      );
    }
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: Padding(padding: _cornerSafe, child: swipeable),
        ),
        Positioned(
          left: ValueConstants.zeroDouble,
          right: ValueConstants.zeroDouble,
          bottom: ValueConstants.zeroDouble,
          child: Center(child: dots),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxs),
            child: Stack(
              children: <Widget>[
                Align(
                  alignment: _buttonsAt(design),
                  child: PhoneGlass(child: top),
                ),
                if (playerBar != null)
                  Align(
                    alignment: Alignment.topLeft,
                    child: PhoneGlass(child: playerBar),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
