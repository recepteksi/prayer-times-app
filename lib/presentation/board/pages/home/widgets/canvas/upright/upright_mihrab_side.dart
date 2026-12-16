import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/fajr_badge.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/time_cell.dart';

/// One side of the upright "Mihrap": three times against the middle of the
/// screen, the [morning] ones with the pill between İmsak and Güneş.
class UprightMihrabSide extends StatelessWidget {
  const UprightMihrabSide(this.b, {required this.morning, super.key});

  static const int _half = 3;

  final Board b;
  final bool morning;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: morning ? Alignment.topRight : Alignment.topLeft,
    child: Column(
      crossAxisAlignment: morning
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        for (
          var i = morning ? 0 : _half;
          i < (morning ? _half : b.count);
          i++
        ) ...[
          if (i % _half > 0) const SizedBox(height: 22),
          TimeCell(b, i, align: morning ? TextAlign.right : TextAlign.left),
          if (i == 0 && b.fajrPrayer != null) FajrBadge(b, size: 22),
        ],
      ],
    ),
  );
}
