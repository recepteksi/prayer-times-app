import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';

/// The mihrab's pointed arch and star. The defaults draw the TV arch on the
/// 1280×720 canvas; the upright canvas passes its own sides, top, spring
/// line, bottom and star height.
class ArchPainter extends CustomPainter {
  const ArchPainter({
    this.left = 420,
    this.right = 860,
    this.top = 64,
    this.spring = 260,
    this.bottom = 668,
    this.starY = 40,
  });

  final double left;
  final double right;
  final double top;
  final double spring;
  final double bottom;
  final double starY;

  @override
  void paint(Canvas canvas, Size size) {
    Path arch(double inset) {
      final l = left + inset,
          r = right - inset,
          top = this.top + inset * 1.6,
          cx = (left + right) / 2;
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
    canvas.translate((left + right) / 2, starY);
    final star = Paint()..color = AppPalette.accent.withValues(alpha: .7);
    for (var k = 0; k < 2; k++) {
      canvas.rotate(.785398);
      canvas.drawRect(const Rect.fromLTWH(-5, -5, 10, 10), star);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ArchPainter old) =>
      old.left != left || old.top != top || old.bottom != bottom;
}
