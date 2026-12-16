import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';

/// The first line of an upright design: place and dates, and the clock.
class UprightHeader extends StatelessWidget {
  const UprightHeader(this.b, {super.key});

  final Board b;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: DateBlock(b, size: 30)),
      Clock(b, size: 100),
    ],
  );
}
