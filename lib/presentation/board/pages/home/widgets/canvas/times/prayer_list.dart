import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/board/enums/tile_state_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/fajr_badge.dart';

/// Six rows, name left and time right; the current one is highlighted. The
/// morning prayer pill lies between the first two, [fajrGap] apart: more in a
/// narrow list, where it would cover the names and times.
class PrayerList extends StatelessWidget {
  const PrayerList(
    this.board, {
    super.key,
    this.rowHeight = 52,
    this.fajrGap = _gap,
  });

  final Board board;
  static const double _gap = 4;

  final double rowHeight;
  final double fajrGap;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [for (var i = 0; i < board.count; i++) _row(i)],
      ),
      if (board.fajrPrayer != null)
        Positioned(
          left: 0,
          right: 0,
          top: rowHeight + fajrGap / 2,
          child: FractionalTranslation(
            translation: const Offset(0, -.5),
            child: Center(
              child: FajrBadge(board, size: (rowHeight * .34).clamp(16, 20)),
            ),
          ),
        ),
    ],
  );

  Widget _row(int i) {
    final state = board.schedule.stateOf(i);
    final current = state == TileStateEnum.current;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      height: rowHeight,
      margin: EdgeInsets.only(
        bottom: i == 0 && board.fajrPrayer != null ? fajrGap : _gap,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: current
            ? AppPalette.accent.withValues(alpha: .14)
            : (AppPalette.photo ? AppPalette.box : null),
        borderRadius: BorderRadius.circular(12),
        border: current
            ? Border.all(color: AppPalette.accent, width: 1.5)
            : Border(
                bottom: BorderSide(
                  color: AppPalette.white.withValues(alpha: .07),
                ),
              ),
      ),
      child: Opacity(
        opacity: state == TileStateEnum.past ? .5 : 1,
        child: Row(
          children: [
            AppText(
              board.nameAt(i),
              style: TextStyle(
                color: current
                    ? AppPalette.accent
                    : (state == TileStateEnum.next
                          ? AppPalette.ink
                          : AppPalette.muted),
                fontSize: rowHeight * .5,
                fontWeight: current ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            const Spacer(),
            AppText(
              board.timeAt(i),
              style: TextStyle(
                color: AppPalette.ink,
                fontSize: rowHeight * .66,
                fontWeight: current ? FontWeight.w500 : FontWeight.w300,
                fontFeatures: AppPalette.tabular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
