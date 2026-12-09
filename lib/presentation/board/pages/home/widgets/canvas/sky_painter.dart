import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/sky_palette.dart';

/// Full-screen background: sky gradient, faint stars, horizon glow and a
/// mosque silhouette resting on the horizon line at [horizonY].
///
/// [mosqueScale]: 0 hides the mosque and the horizon line.
class SkyPainter extends CustomPainter {
  SkyPainter({
    required this.palette,
    required this.horizonY,
    this.mosqueScale = 1,
  });

  final SkyPalette palette;
  final double horizonY;

  final double mosqueScale;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.top, palette.bottom, palette.top],
          stops: const [0, .62, 1],
        ).createShader(rect),
    );

    if (palette.glow.a > 0) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width / 2, horizonY),
          width: size.width * 1.3,
          height: 360,
        ),
        Paint()
          ..shader =
              RadialGradient(
                colors: [palette.glow, palette.glow.withValues(alpha: 0)],
              ).createShader(
                Rect.fromCenter(
                  center: Offset(size.width / 2, horizonY),
                  width: size.width * 1.3,
                  height: 360,
                ),
              ),
      );
    }

    if (palette.starAlpha > 0) {
      final rnd = math.Random(7);
      final star = Paint();
      for (var i = 0; i < 90; i++) {
        final o = Offset(
          rnd.nextDouble() * size.width,
          rnd.nextDouble() * horizonY * .8,
        );
        final r = rnd.nextDouble() * 1.1 + .3;
        star.color = AppPalette.white.withValues(
          alpha: (rnd.nextDouble() * .35 + .08) * palette.starAlpha,
        );
        canvas.drawCircle(o, r, star);
      }
    }

    if (mosqueScale > 0) _mosque(canvas, size);
  }

  void _mosque(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final b = horizonY;
    final body = Path();

    void dome(double x, double baseY, double r, double h) {
      body.addRect(Rect.fromLTRB(x - r - 6, baseY - h * .28, x + r + 6, baseY));
      final top = baseY - h * .28;
      body.moveTo(x - r, top);
      body.cubicTo(x - r, top - h * .55, x - r * .35, top - h * .9, x, top - h);
      body.cubicTo(x + r * .35, top - h * .9, x + r, top - h * .55, x + r, top);
      body.close();
      body.addRect(Rect.fromLTWH(x - 1.2, top - h - h * .22, 2.4, h * .22));
      body.addOval(
        Rect.fromCircle(center: Offset(x, top - h - h * .12), radius: 3),
      );
    }

    void minaret(double x, double height) {
      const w = 14.0;
      body.addRect(Rect.fromLTRB(x - w / 2, b - height, x + w / 2, b));
      for (final f in [.45, .72]) {
        body.addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              x - w / 2 - 6,
              b - height * f - 5,
              x + w / 2 + 6,
              b - height * f + 2,
            ),
            const Radius.circular(2),
          ),
        );
      }
      body.moveTo(x - w / 2, b - height);
      body.lineTo(x, b - height - 46);
      body.lineTo(x + w / 2, b - height);
      body.close();
      body.addRect(Rect.fromLTWH(x - 1, b - height - 62, 2, 16));
    }

    body.addRect(Rect.fromLTRB(cx - 340, b - 30, cx + 340, b));
    dome(cx - 285, b - 30, 30, 52);
    dome(cx + 285, b - 30, 30, 52);
    dome(cx - 185, b - 30, 54, 86);
    dome(cx + 185, b - 30, 54, 86);
    dome(cx, b - 30, 100, 100);
    minaret(cx - 395, 215);
    minaret(cx + 395, 215);
    minaret(cx - 455, 180);
    minaret(cx + 455, 180);

    canvas.save();
    canvas.translate(cx, b);
    canvas.scale(mosqueScale);
    canvas.translate(-cx, -b);
    canvas.drawPath(
      body,
      Paint()..color = AppPalette.mosque.withValues(alpha: .55),
    );
    canvas.restore();
    final line = Rect.fromLTWH(0, b, size.width, 1);
    canvas.drawRect(
      line,
      Paint()
        ..shader = LinearGradient(
          colors: [
            AppPalette.accent.withValues(alpha: 0),
            AppPalette.accent.withValues(alpha: .45),
            AppPalette.accent.withValues(alpha: 0),
          ],
        ).createShader(line),
    );
  }

  @override
  bool shouldRepaint(SkyPainter old) =>
      old.palette != palette ||
      old.horizonY != horizonY ||
      old.mosqueScale != mosqueScale;
}
