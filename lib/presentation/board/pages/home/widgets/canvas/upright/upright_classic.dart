import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/prayer_grid.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/upright/upright_header.dart';

/// "Klasik", upright: a big countdown in the sky and 2×3 large tiles over the
/// mosque.
class UprightClassic extends StatelessWidget {
  const UprightClassic(this.b, {super.key});

  final Board b;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 20, 14, 16),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: UprightHeader(b),
        ),
        Expanded(
          child: Align(
            alignment: const Alignment(0, -.35),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Countdown(b, labelSize: 32, digitSize: 158),
            ),
          ),
        ),
        PrayerGrid(b, height: 224),
      ],
    ),
  );
}
