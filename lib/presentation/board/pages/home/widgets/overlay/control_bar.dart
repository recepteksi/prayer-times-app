import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_control_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_opacity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_radii.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/bar_button.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/overlay/mode_button.dart';
import 'package:quran_sync/quran_sync.dart';

/// For a mouse or touch screen (computer, tablet, TV browser with a pointer):
/// the remote's functions as buttons along the bottom — the mode, ◂ ▸, and on
/// a Quran screen ⏮ ⏯ ⏭, the volume and the Quran menu. While the pointer is
/// over it, it stays up. [quranScreen] is a Quran design with a reading.
class ControlBar extends StatelessWidget {
  const ControlBar({
    required this.cubit,
    required this.quranScreen,
    required this.onSettings,
    required this.onQuranMenu,
    super.key,
  });

  static const double _bottom = 18;

  final HomeCubit cubit;
  final bool quranScreen;
  final VoidCallback onSettings;
  final VoidCallback onQuranMenu;

  @override
  Widget build(BuildContext context) {
    final QuranPlayer? p = cubit.quran?.player;
    void control(QuranControlEnum c) => cubit.controlQuran(c);
    return Positioned(
      left: ValueConstants.zeroDouble,
      right: ValueConstants.zeroDouble,
      bottom: _bottom,
      child: Center(
        child: MouseRegion(
          onEnter: (_) => cubit.overBar = true,
          onExit: (_) => cubit.overBar = false,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppPalette.tinted(AppPalette.glass),
              borderRadius: BorderRadius.circular(AppRadii.bar),
              border: Border.all(
                color: AppPalette.white.withValues(alpha: AppOpacity.pillFill),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (cubit.quran != null)
                  ModeButton(
                    quranMode: cubit.state.board.settings.design.isQuran,
                    onTap: cubit.switchMode,
                  ),
                BarButton(
                  Icons.chevron_left,
                  strings.barPreviousDesign,
                  () => cubit.switchDesign(ValueConstants.minusOne),
                ),
                if (quranScreen && p != null) ...<Widget>[
                  BarButton(
                    Icons.skip_previous,
                    strings.barPreviousAyah,
                    () => control(QuranControlEnum.previousAyah),
                  ),
                  ListenableBuilder(
                    listenable: Listenable.merge(<Listenable>[
                      p.userPaused,
                      p.needsGesture,
                    ]),
                    builder: (_, _) {
                      final bool paused =
                          p.userPaused.value || p.needsGesture.value;
                      return BarButton(
                        paused ? Icons.play_arrow : Icons.pause,
                        paused ? strings.quranResume : strings.quranPause,
                        cubit.barTogglePause,
                        big: true,
                      );
                    },
                  ),
                  BarButton(
                    Icons.skip_next,
                    strings.barNextAyah,
                    () => control(QuranControlEnum.nextAyah),
                  ),
                  BarButton(
                    Icons.volume_down,
                    strings.barVolumeDown,
                    () => control(QuranControlEnum.volumeDown),
                  ),
                  BarButton(
                    Icons.volume_up,
                    strings.barVolumeUp,
                    () => control(QuranControlEnum.volumeUp),
                  ),
                  BarButton(
                    Icons.menu_book,
                    strings.quranMenuTitle,
                    onQuranMenu,
                  ),
                ],
                BarButton(Icons.settings, strings.settings, onSettings),
                BarButton(
                  Icons.chevron_right,
                  strings.barNextDesign,
                  () => cubit.switchDesign(ValueConstants.one),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
