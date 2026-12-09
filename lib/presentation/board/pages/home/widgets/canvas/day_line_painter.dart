import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/board/enums/tile_state_enum.dart';
import 'package:prayer_times_tv/domain/board/read_models/schedule_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';

/// [fajr]: Where the morning prayer falls on the line, if shown.
class DayLinePainter extends CustomPainter {
  const DayLinePainter({
    required this.points,
    required this.now,
    required this.y,
    required this.schedule,
    this.fajr,
  });

  final List<double> points;

  final double? fajr;
  final double now;
  final double y;
  final ScheduleReadModel schedule;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      Paint()
        ..color = AppPalette.hairline.withValues(alpha: .25)
        ..strokeWidth = 1.5,
    );
    canvas.drawLine(
      Offset(0, y),
      Offset(now, y),
      Paint()
        ..color = AppPalette.accent.withValues(alpha: .6)
        ..strokeWidth = 2,
    );
    for (var i = 0; i < points.length; i++) {
      final state = schedule.stateOf(i);
      final c = Offset(points[i], y);
      if (state == TileStateEnum.current) {
        canvas.drawCircle(c, 8, Paint()..color = AppPalette.accent);
      } else if (state == TileStateEnum.past) {
        canvas.drawCircle(
          c,
          5,
          Paint()..color = AppPalette.accent.withValues(alpha: .6),
        );
      } else {
        canvas.drawCircle(
          c,
          6,
          Paint()..color = AppPalette.tinted(AppPalette.timeline),
        );
        canvas.drawCircle(
          c,
          6,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = state == TileStateEnum.next
                ? AppPalette.accent
                : AppPalette.muted,
        );
      }
    }
    if (fajr != null) {
      canvas.save();
      canvas.translate(fajr!, y);
      canvas.rotate(.785398);
      canvas.drawRect(
        const Rect.fromLTWH(-5, -5, 10, 10),
        Paint()..color = AppPalette.accent,
      );
      canvas.restore();
    }
    canvas.drawLine(
      Offset(now, y - 14),
      Offset(now, y + 14),
      Paint()
        ..color = AppPalette.accent
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(DayLinePainter old) =>
      old.now != now ||
      old.points != points ||
      old.schedule != schedule ||
      old.fajr != fajr;
}
