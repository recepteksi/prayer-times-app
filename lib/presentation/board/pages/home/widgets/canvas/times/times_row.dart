import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/board/enums/tile_state_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/fajr_badge.dart';

/// Plain text columns between hairlines: all six times, or the ones [from]–[to]
/// (the upright canvas sets them in two rows).
class TimesRow extends StatelessWidget {
  const TimesRow(this.b, {super.key, this.from = 0, this.to});

  final Board b;
  final int from;
  final int? to;

  int get _end => to ?? b.count;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) => Stack(
      clipBehavior: Clip.none,
      children: [
        Row(
          children: [
            for (var i = from; i < _end; i++) ...[
              if (i > from)
                Container(
                  width: 1,
                  height: 56,
                  color: AppPalette.white.withValues(alpha: .1),
                ),
              Expanded(child: _cell(i)),
            ],
          ],
        ),
        if (b.fajrPrayer != null && from == 0)
          FajrBadge.at(
            b,
            x: (box.maxWidth - _end + 1) / _end + .5,
            y: to == null ? -8 : -24,
            width: box.maxWidth,
            size: 20,
          ),
      ],
    ),
  );

  Widget _cell(int i) {
    final state = b.schedule.stateOf(i);
    final current = state == TileStateEnum.current;
    return Opacity(
      opacity: state == TileStateEnum.past ? .45 : 1,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppText(
            b.nameAt(i),
            style: TextStyle(
              color: current
                  ? AppPalette.accent
                  : (state == TileStateEnum.next
                        ? AppPalette.ink
                        : AppPalette.muted),
              fontSize: 29,
              fontWeight: current ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          AppText(
            b.timeAt(i),
            style: TextStyle(
              color: current ? AppPalette.accent : AppPalette.ink,
              fontSize: 64,
              fontWeight: current ? FontWeight.w400 : FontWeight.w200,
              fontFeatures: AppPalette.tabular,
            ),
          ),
        ],
      ),
    );
  }
}
