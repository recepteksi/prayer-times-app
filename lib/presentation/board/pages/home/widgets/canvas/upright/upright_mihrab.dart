import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/backdrop/arch_painter.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/upright/upright_mihrab_side.dart';

/// "Mihrap", upright: the arch holding the clock, the times on both sides below; what a tall phone has beyond [_needed] goes to both.
class UprightMihrab extends StatelessWidget {
  const UprightMihrab(this.b, {super.key});

  static const double _needed = 1200;

  final Board b;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final double spare = math.max(0, box.maxHeight - _needed) / 2;
      return Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: ArchPainter(
                  left: 70,
                  right: 650,
                  top: 40,
                  spring: 290 + spare / 2,
                  bottom: 660 + spare,
                  starY: 18,
                ),
              ),
            ),
          ),
          Positioned(
            left: 90,
            right: 90,
            top: 200 + spare / 2,
            height: 450 + spare / 2,
            child: FittedBox(
              child: Column(
                children: [
                  DateBlock(b, size: 30, align: CrossAxisAlignment.center),
                  const SizedBox(height: 24),
                  Clock(b, size: 136),
                  const SizedBox(height: 26),
                  Countdown(b, labelSize: 21, digitSize: 78),
                ],
              ),
            ),
          ),
          Positioned(
            left: 14,
            right: 14,
            top: 690 + spare,
            bottom: 10,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: UprightMihrabSide(b, morning: true)),
                const SizedBox(width: 36),
                Expanded(child: UprightMihrabSide(b, morning: false)),
              ],
            ),
          ),
        ],
      );
    },
  );
}
