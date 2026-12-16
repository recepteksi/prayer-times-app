import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/seconds.dart';

/// "HH:MM" with the seconds set smaller beside it.
class Clock extends StatelessWidget {
  const Clock(
    this.board, {
    super.key,
    required this.size,
    this.weight = FontWeight.w300,
  });

  final Board board;
  final double size;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      AppText(
        '${DateCopy.two(board.now.hour)}:${DateCopy.two(board.now.minute)}',
        style: TextStyle(
          color: AppPalette.ink,
          fontSize: size,
          height: 1,
          fontWeight: weight,
          fontFeatures: AppPalette.tabular,
        ),
      ),
      SizedBox(width: size * .09),
      Seconds(board.clock, size: size * .3),
    ],
  );
}
