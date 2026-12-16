import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/string_lists.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';

/// "PENDİK / İSTANBUL", date with weekday, Hijri date.
class DateBlock extends StatelessWidget {
  const DateBlock(
    this.board, {
    super.key,
    required this.size,
    this.align = CrossAxisAlignment.start,
  });

  final Board board;
  final double size;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: align,
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.place_outlined,
            color: AppPalette.accent,
            size: size * .66,
          ),
          const SizedBox(width: 6),
          AppText(
            strings.upper(board.place),
            style: TextStyle(
              color: AppPalette.accent,
              fontSize: size * .56,
              letterSpacing: 3,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      SizedBox(height: size * .4),
      AppText(
        '${DateCopy.long(board.now)}  ·  ${DateCopy.weekday(board.now)}',
        style: TextStyle(
          color: AppPalette.ink,
          fontSize: size,
          fontWeight: FontWeight.w400,
        ),
      ),
      if (board.today.hijri != null) ...[
        SizedBox(height: size * .18),
        AppText(
          board.today.hijri!,
          style: TextStyle(color: AppPalette.muted, fontSize: size * .7),
        ),
      ],
    ],
  );
}
