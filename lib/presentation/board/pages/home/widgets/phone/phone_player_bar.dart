import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_control_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_icon_button.dart';
import 'package:quran_sync/quran_sync.dart';

/// Phones and tablets, on the Kur'an tab: ⏮ ⏯ ⏭ always at hand above the
/// tabs, like a music app's player (the remote's ▲ and media keys). The
/// phone's own buttons set the volume.
class PhonePlayerBar extends StatelessWidget {
  const PhonePlayerBar({required this.cubit, required this.player, super.key});

  static const double _icon = 30;
  static const double _bigIcon = 44;

  final HomeCubit cubit;
  final QuranPlayer player;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: <Widget>[
      AppIconButton(
        onPressed: () => cubit.play.control(QuranControlEnum.previousAyah),
        tooltip: strings.barPreviousAyah,
        icon: Icons.skip_previous,
        size: _icon,
        color: AppPalette.ink,
      ),
      ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[
          player.userPaused,
          player.needsGesture,
        ]),
        builder: (_, _) {
          final bool paused =
              player.userPaused.value || player.needsGesture.value;
          return AppIconButton(
            onPressed: cubit.play.barTogglePause,
            tooltip: paused ? strings.quranResume : strings.quranPause,
            icon: paused ? Icons.play_circle_filled : Icons.pause_circle_filled,
            size: _bigIcon,
            color: AppPalette.accent,
          );
        },
      ),
      AppIconButton(
        onPressed: () => cubit.play.control(QuranControlEnum.nextAyah),
        tooltip: strings.barNextAyah,
        icon: Icons.skip_next,
        size: _icon,
        color: AppPalette.ink,
      ),
    ],
  );
}
