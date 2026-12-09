import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/board/enums/tile_state_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/fajr_badge.dart';

/// Six times as plain text columns between hairlines.
class TimesRow extends StatelessWidget {
  const TimesRow(this.b, {super.key});

  final Board b;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) => Stack(
      clipBehavior: Clip.none,
      children: [
        Row(
          children: [
            for (var i = 0; i < b.count; i++) ...[
              if (i > 0)
                Container(
                  width: 1,
                  height: 56,
                  color: AppPalette.white.withValues(alpha: .1),
                ),
              Expanded(child: _cell(i)),
            ],
          ],
        ),
        if (b.fajrPrayer != null)
          FajrBadge.at(
            b,
            x: (box.maxWidth - b.count + 1) / b.count + .5,
            y: -8,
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
