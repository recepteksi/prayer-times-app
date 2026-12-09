import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';

class ArchPainter extends CustomPainter {
  const ArchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    Path arch(double inset) {
      final l = 420 + inset,
          r = 860 - inset,
          top = 64 + inset * 1.6,
          spring = 260.0,
          bottom = 668.0;
      const cx = 640.0;
      return Path()
        ..moveTo(l, bottom)
        ..lineTo(l, spring)
        ..cubicTo(l, spring - 110, cx - 60, top + 60, cx, top)
        ..cubicTo(cx + 60, top + 60, r, spring - 110, r, spring)
        ..lineTo(r, bottom);
    }

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = AppPalette.accent.withValues(alpha: .55);
    canvas.drawPath(arch(0), line);
    canvas.drawPath(
      arch(12),
      line..color = AppPalette.accent.withValues(alpha: .2),
    );
    canvas.save();
    canvas.translate(640, 40);
    final star = Paint()..color = AppPalette.accent.withValues(alpha: .7);
    for (var k = 0; k < 2; k++) {
      canvas.rotate(.785398);
      canvas.drawRect(const Rect.fromLTWH(-5, -5, 10, 10), star);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ArchPainter old) => false;
}
