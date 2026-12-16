import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_grid.dart';

/// "Saat", upright: the clock as wide as the screen, the countdown under it and
/// the times in two rows, as large as they get.
class UprightClock extends StatelessWidget {
  const UprightClock(this.b, {super.key});

  final Board b;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 28, 14, 16),
    child: Column(
      children: [
        DateBlock(b, size: 34, align: CrossAxisAlignment.center),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Flexible(
                flex: 3,
                child: FittedBox(
                  child: Clock(b, size: 230, weight: FontWeight.w200),
                ),
              ),
              Flexible(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Countdown(b, labelSize: 28, digitSize: 96),
                ),
              ),
            ],
          ),
        ),
        PrayerGrid(b, height: 210),
      ],
    ),
  );
}
