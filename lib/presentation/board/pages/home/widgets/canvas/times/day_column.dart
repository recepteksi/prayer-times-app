import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/board/enums/tile_state_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/day_column_painter.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/fajr_badge.dart';

/// "Gün çizelgesi" on the upright canvas: the day as a line from top to
/// bottom, six points on it (name left, time right), the part already lived
/// in the accent with a dot at now. Points are placed by the clock, but kept
/// at least [_minGap] apart so close times stay readable: the knots (start,
/// the six times, end) are spread, then fitted to the height, and now is
/// placed between its two knots. With the morning prayer pill, İmsak and
/// Güneş keep [_fajrGap] apart so the pill sits clear between them.
class DayColumn extends StatelessWidget {
  const DayColumn(this.b, {super.key});

  static const double _minGap = 84;
  static const double _fajrGap = 152;
  static const double _labelHeight = 80;
  static const double _side = 30;

  final Board b;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final n = b.count, h = box.maxHeight, cx = box.maxWidth / 2;
      final m = [for (var i = 0; i < n; i++) b.schedule.minutes[i]];
      final start = m.first - 45, end = m.last + 45;
      final mins = [start, ...m, end];
      final ys = [for (final t in mins) (t - start) / (end - start) * h];
      for (var i = 2; i < ys.length - 1; i++) {
        final gap = i == 2 && b.fajrPrayer != null ? _fajrGap : _minGap;
        if (ys[i] - ys[i - 1] < gap) ys[i] = ys[i - 1] + gap;
      }
      if (ys[ys.length - 2] > h - _minGap / 2) {
        final k = (h - _minGap / 2) / ys[ys.length - 2];
        for (var i = 0; i < ys.length - 1; i++) {
          ys[i] *= k;
        }
      }
      ys[ys.length - 1] = h;
      double y(int minutes) {
        if (minutes <= mins.first) return 0;
        for (var i = 1; i < mins.length; i++) {
          if (minutes <= mins[i]) {
            final f = (minutes - mins[i - 1]) / (mins[i] - mins[i - 1]);
            return ys[i - 1] + (ys[i] - ys[i - 1]) * f;
          }
        }
        return h;
      }

      final points = [for (var i = 0; i < n; i++) ys[i + 1]];
      final now = y(b.now.hour * 60 + b.now.minute);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: DayColumnPainter(
                x: cx,
                points: points,
                now: now,
                states: [for (var i = 0; i < n; i++) b.schedule.stateOf(i)],
              ),
            ),
          ),
          for (var i = 0; i < n; i++) ...[
            Positioned(
              left: 0,
              right: box.maxWidth - cx + _side,
              top: points[i] - _labelHeight / 2,
              height: _labelHeight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: _label(i, name: true),
              ),
            ),
            Positioned(
              left: cx + _side,
              right: 0,
              top: points[i] - _labelHeight / 2,
              height: _labelHeight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: _label(i, name: false),
              ),
            ),
          ],
          if (b.fajrPrayer != null)
            FajrBadge.at(
              b,
              x: cx,
              y: y(b.fajrPrayer!),
              width: box.maxWidth,
              size: 22,
            ),
        ],
      );
    },
  );

  Widget _label(int i, {required bool name}) {
    final state = b.schedule.stateOf(i);
    final current = state == TileStateEnum.current;
    return Opacity(
      opacity: state == TileStateEnum.past ? .45 : 1,
      child: name
          ? AppText(
              b.nameAt(i),
              style: TextStyle(
                color: current
                    ? AppPalette.accent
                    : (state == TileStateEnum.next
                          ? AppPalette.ink
                          : AppPalette.muted),
                fontSize: 46,
                fontWeight: current ? FontWeight.w600 : FontWeight.w400,
              ),
            )
          : AppText(
              b.timeAt(i),
              style: TextStyle(
                color: current ? AppPalette.accent : AppPalette.ink,
                fontSize: 68,
                fontWeight: current ? FontWeight.w500 : FontWeight.w300,
                fontFeatures: AppPalette.tabular,
              ),
            ),
    );
  }
}
