import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/board/enums/tile_state_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/string_lists.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';

/// Prayer name above its time; the current one in the AppPalette.accent with a AppPalette.hairline.
class TimeCell extends StatelessWidget {
  const TimeCell(this.b, this.i, {super.key, required this.align});

  final Board b;
  final int i;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final state = b.schedule.stateOf(i);
    final current = state == TileStateEnum.current;
    final end = align == TextAlign.right;
    return Opacity(
      opacity: state == TileStateEnum.past ? .45 : 1,
      child: Column(
        crossAxisAlignment: end
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          AppText(
            strings.upper(b.nameAt(i)),
            style: TextStyle(
              color: current
                  ? AppPalette.accent
                  : (state == TileStateEnum.next
                        ? AppPalette.ink
                        : AppPalette.muted),
              fontSize: 27,
              letterSpacing: 4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          AppText(
            b.timeAt(i),
            style: TextStyle(
              color: AppPalette.ink,
              fontSize: 94,
              height: 1.05,
              fontWeight: current ? FontWeight.w400 : FontWeight.w200,
              fontFeatures: AppPalette.tabular,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: current ? 56 : 0,
            height: 1.5,
            color: AppPalette.accent,
          ),
        ],
      ),
    );
  }
}
