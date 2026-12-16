import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/day_column.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/upright/upright_header.dart';

/// "Gün çizelgesi", upright: the day as a line from top to bottom.
class UprightTimeline extends StatelessWidget {
  const UprightTimeline(this.b, {super.key});

  final Board b;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(28, 20, 28, 20),
    child: Column(
      children: [
        UprightHeader(b),
        const SizedBox(height: 30),
        Countdown(b, labelSize: 26, digitSize: 124),
        const SizedBox(height: 20),
        Expanded(child: DayColumn(b)),
      ],
    ),
  );
}
