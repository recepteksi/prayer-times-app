import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/domain/board/rules/board_clock_rules.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/design_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/fitted_canvas.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/frame/home_keys.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/home_menu_items.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/menu_panel.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/clock_warning.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/control_bar.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/corner_button.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/design_name_pill.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/footer_notice.dart';

/// The board on its fixed [canvas] (1280×720, or upright on a phone), scaled
/// to the space it gets with tight constraints (a browser wider than 1280
/// scales it up too); the sky behind it unless a photo or touch draws its
/// own; the overlays on top (design name, wrong-clock warning, the pointer's
/// control bar or corner button) and, without touch, the menu panel. The
/// designs are keyed by the colour theme, so a theme change rebuilds them
/// (painters included) once while the menu keeps its focus.
class BoardStage extends StatelessWidget {
  const BoardStage({
    required this.cubit,
    required this.state,
    required this.board,
    required this.canvas,
    required this.sky,
    required this.keys,
    required this.items,
    required this.touch,
    required this.portrait,
    required this.quranScreen,
    super.key,
  });

  final HomeCubit cubit;
  final HomeState state;
  final Board board;
  final Size canvas;
  final Widget? sky;
  final HomeKeys keys;
  final HomeMenuItems? items;
  final bool touch;
  final bool portrait;
  final bool quranScreen;

  @override
  Widget build(BuildContext context) {
    final BoardSettingsReadModel s = state.board.settings;
    final HomeMenuState? menu = state is HomeMenuState
        ? state as HomeMenuState
        : null;
    final HomeMenuItems? rows = items;
    final Widget? behind = sky;
    return FittedCanvas(
      base: canvas,
      stretch: touch,
      child: SizedBox.expand(
        child: Stack(
          children: <Widget>[
            if (behind != null) Positioned.fill(child: behind),
            Positioned.fill(
              child: KeyedSubtree(
                key: ValueKey<Object>(s.colors),
                child: Stack(
                  children: <Widget>[
                    ...designLayout(s.design, board, portrait: portrait),
                    FooterNotice(state: state, quran: cubit.quran),
                  ],
                ),
              ),
            ),
            if (state.status.designNameShown)
              DesignNamePill(
                design: s.design,
                withModes: cubit.quran != null && !touch,
              ),
            if (cubit.clock.value.year < BoardClockRules.firstValidYear)
              const ClockWarning(),
            if (state.status.controlsShown && menu == null && !touch)
              ControlBar(
                cubit: cubit,
                quranScreen: quranScreen,
                onSettings: cubit.menu.open,
                onQuranMenu: () => cubit.menu.open(quranMenu: true),
              ),
            if (!state.status.controlsShown &&
                menu == null &&
                cubit.device.usesPointer)
              CornerButton(onTap: cubit.showControls),
            if (menu != null && rows != null && !touch)
              MenuPanel(
                state: menu,
                cubit: cubit,
                items: rows,
                nodes: keys.rows,
                columns: keys.columns(menu),
                portrait: portrait,
              ),
          ],
        ),
      ),
    );
  }
}
