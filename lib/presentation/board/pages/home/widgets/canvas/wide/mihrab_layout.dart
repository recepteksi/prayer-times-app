import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/backdrop/arch_painter.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/fajr_badge.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/time_cell.dart';

/// A AppPalette.hairline pointed arch (mihrab) holding the clock; times on both
/// sides. On a wider canvas (a sideways phone) the arch stays in the middle
/// and the times move out to the edges.
List<Widget> mihrabLayout(Board b) => [
  const Positioned.fill(
    child: Center(
      child: SizedBox(
        width: AppSizes.canvasWidth,
        height: AppSizes.canvasHeight,
        child: RepaintBoundary(child: CustomPaint(painter: ArchPainter())),
      ),
    ),
  ),
  Positioned(
    left: 430,
    right: 430,
    top: 226,
    child: Column(
      children: [
        DateBlock(b, size: 24, align: CrossAxisAlignment.center),
        const SizedBox(height: 24),
        Clock(b, size: 128),
        const SizedBox(height: 26),
        Countdown(b, labelSize: 19, digitSize: 66),
      ],
    ),
  ),
  for (final (side, from, to) in [(-1, 0, 3), (1, 3, b.count)])
    Positioned(
      left: side < 0 ? 12 : null,
      right: side < 0 ? null : 12,
      width: 388,
      top: 24,
      bottom: 14,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: side < 0
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          for (var i = from; i < to; i++) ...[
            TimeCell(b, i, align: side < 0 ? TextAlign.right : TextAlign.left),
            if (i == 0 && b.fajrPrayer != null) FajrBadge(b, size: 22),
          ],
        ],
      ),
    ),
];
