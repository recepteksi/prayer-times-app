import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/board/enums/tile_state_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';

/// The upright day line: a hairline at [x] from top to bottom, the lived
/// part (to [now]) in the accent, a dot per prayer at [points] (filled once
/// its time has come, by [states]) and a ringed dot at now.
class DayColumnPainter extends CustomPainter {
  const DayColumnPainter({
    required this.x,
    required this.points,
    required this.now,
    required this.states,
  });

  final double x;
  final List<double> points;
  final double now;
  final List<TileStateEnum> states;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      Paint()
        ..color = AppPalette.white.withValues(alpha: .15)
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, now),
      Paint()
        ..color = AppPalette.accent
        ..strokeWidth = 3,
    );
    for (var i = 0; i < points.length; i++) {
      final lived =
          states[i] != TileStateEnum.next &&
          states[i] != TileStateEnum.upcoming;
      final c = Offset(x, points[i]);
      canvas.drawCircle(
        c,
        8,
        Paint()..color = lived ? AppPalette.accent : AppPalette.background,
      );
      canvas.drawCircle(
        c,
        8,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = lived
              ? AppPalette.accent
              : AppPalette.white.withValues(alpha: .4),
      );
    }
    canvas.drawCircle(
      Offset(x, now),
      13,
      Paint()..color = AppPalette.accent.withValues(alpha: .25),
    );
    canvas.drawCircle(Offset(x, now), 6, Paint()..color = AppPalette.accent);
  }

  @override
  bool shouldRepaint(DayColumnPainter old) =>
      old.now != now || old.points != points || old.states != states;
}
