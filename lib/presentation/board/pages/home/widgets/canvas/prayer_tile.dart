import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/board/enums/tile_state_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// A prayer card: name above, time below. [height] scales the type.
class PrayerTile extends StatelessWidget {
  const PrayerTile({
    super.key,
    required this.name,
    required this.time,
    required this.state,
    this.height = 150,
  });

  final String name;
  final String time;
  final TileStateEnum state;
  final double height;

  @override
  Widget build(BuildContext context) {
    final current = state == TileStateEnum.current;
    final k = height / 150;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      height: height,
      decoration: BoxDecoration(
        color: current
            ? AppPalette.accent.withValues(alpha: .14)
            : AppPalette.white.withValues(alpha: .045),
        borderRadius: BorderRadius.circular(18 * k.clamp(.7, 1)),
        border: Border.all(
          color: current
              ? AppPalette.accent
              : state == TileStateEnum.next
              ? AppPalette.accent.withValues(alpha: .35)
              : AppPalette.white.withValues(alpha: .08),
          width: current ? 2 : 1,
        ),
      ),
      child: Opacity(
        opacity: state == TileStateEnum.past ? .5 : 1,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AppText(
                  name,
                  style: TextStyle(
                    color: current ? AppPalette.accent : AppPalette.muted,
                    fontSize: 25 * k.clamp(.75, 1.4),
                    fontWeight: current ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
            SizedBox(height: 6 * k),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AppText(
                  time,
                  style: TextStyle(
                    color: AppPalette.ink,
                    fontSize: 60 * k,
                    height: 1.1,
                    fontWeight: current ? FontWeight.w500 : FontWeight.w300,
                    fontFeatures: AppPalette.tabular,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
