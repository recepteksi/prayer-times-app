import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/fajr_badge.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_tile.dart';

/// Six tiles side by side.
class PrayerStrip extends StatelessWidget {
  const PrayerStrip(this.board, {super.key, this.height = 150, this.gap = 14});

  final Board board;
  final double height;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final tile = (box.maxWidth - gap * (board.count - 1)) / board.count;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            children: [
              for (var i = 0; i < board.count; i++) ...[
                if (i > 0) SizedBox(width: gap),
                Expanded(
                  child: PrayerTile(
                    name: board.nameAt(i),
                    time: board.timeAt(i),
                    state: board.schedule.stateOf(i),
                    height: height,
                  ),
                ),
              ],
            ],
          ),
          if (board.fajrPrayer != null)
            FajrBadge.at(
              board,
              x: tile + gap / 2,
              y: 0,
              width: box.maxWidth,
              size: (height / 8.5).clamp(17, 23),
            ),
        ],
      );
    },
  );
}
