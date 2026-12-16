import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/fajr_badge.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_tile.dart';

/// The six tiles in two rows of three (the upright canvas): the large tiles
/// of "Klasik" where six side by side would be too narrow. The morning
/// prayer pill sits between İmsak and Güneş, as on the strip.
class PrayerGrid extends StatelessWidget {
  const PrayerGrid(this.board, {super.key, this.height = 200, this.gap = 12});

  static const int _perRow = 3;

  final Board board;
  final double height;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final tile = (box.maxWidth - gap * (_perRow - 1)) / _perRow;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var row = 0; row * _perRow < board.count; row++) ...[
                if (row > 0) SizedBox(height: gap),
                Row(
                  children: [
                    for (
                      var i = row * _perRow;
                      i < (row + 1) * _perRow && i < board.count;
                      i++
                    ) ...[
                      if (i > row * _perRow) SizedBox(width: gap),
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
