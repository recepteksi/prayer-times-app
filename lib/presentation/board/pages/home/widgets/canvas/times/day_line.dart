import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/board/enums/tile_state_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/day_line_painter.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/fajr_badge.dart';

class DayLine extends StatelessWidget {
  const DayLine(this.b, {super.key});

  final Board b;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final n = b.count, w = box.maxWidth;
      final m = [for (var i = 0; i < n; i++) b.schedule.minutes[i]];
      final start = m.first - 45, end = m.last + 45;
      double x(int minutes) =>
          ((minutes - start) / (end - start)).clamp(0, 1) * w;
      final points = [for (final t in m) x(t)];
      final now = b.now.hour * 60 + b.now.minute;
      double room(int i) {
        final left = i == 0 ? points[0] * 2 : points[i] - points[i - 1];
        final right = i == n - 1
            ? (w - points[i]) * 2
            : points[i + 1] - points[i];
        return (left < right ? left : right).clamp(40, 190) - 18;
      }

      const lineY = 86.0;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: DayLinePainter(
                points: points,
                now: x(now),
                y: lineY,
                schedule: b.schedule,
                fajr: b.fajrPrayer == null ? null : x(b.fajrPrayer!),
              ),
            ),
          ),
          for (var i = 0; i < n; i++)
            Positioned(
              left: points[i] - room(i) / 2,
              width: room(i),
              top: 0,
              height: 56,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomCenter,
                child: _label(i, above: true),
              ),
            ),
          for (var i = 0; i < n; i++)
            Positioned(
              left: points[i] - room(i) / 2,
              width: room(i),
              top: lineY + 22,
              height: 60,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topCenter,
                child: _label(i, above: false),
              ),
            ),
          if (b.fajrPrayer != null)
            FajrBadge.at(
              b,
              x: (points[0] + points[1]) / 2,
              y: lineY + 112,
              width: box.maxWidth,
              size: 18,
            ),
        ],
      );
    },
  );

  Widget _label(int i, {required bool above}) {
    final state = b.schedule.stateOf(i);
    final current = state == TileStateEnum.current;
    final dim = state == TileStateEnum.past ? .45 : 1.0;
    return Opacity(
      opacity: dim,
      child: above
          ? AppText(
              b.nameAt(i),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: current
                    ? AppPalette.accent
                    : (state == TileStateEnum.next
                          ? AppPalette.ink
                          : AppPalette.muted),
                fontSize: 33,
                fontWeight: current ? FontWeight.w600 : FontWeight.w400,
              ),
            )
          : AppText(
              b.timeAt(i),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppPalette.ink,
                fontSize: 56,
                fontWeight: current ? FontWeight.w500 : FontWeight.w300,
                fontFeatures: AppPalette.tabular,
              ),
            ),
    );
  }
}
