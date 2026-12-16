import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/string_lists.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/fajr_badge_delegate.dart';

/// "SABAH NAMAZI 06:57": the mosque's morning prayer as a small pill laid over
/// the boundary between İmsak and Güneş, so the six times keep their room.
///
/// [at]: Centred on (`x`, `y`) inside a Stack `width` wide; near a side it
/// moves inwards instead of running off the screen (a phone's narrow tiles).
class FajrBadge extends StatelessWidget {
  const FajrBadge(this.board, {super.key, this.size = 16});

  final Board board;
  final double size;

  static Widget at(
    Board board, {
    required double x,
    required double y,
    required double width,
    double size = 16,
  }) => Positioned(
    left: 0,
    width: width,
    top: y - size * 1.5,
    height: size * 3,
    child: CustomSingleChildLayout(
      delegate: FajrBadgeDelegate(x),
      child: FajrBadge(board, size: size),
    ),
  );

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: size * .85, vertical: size * .28),
    decoration: BoxDecoration(
      color: AppPalette.tinted(AppPalette.card),
      borderRadius: BorderRadius.circular(size * 2),
      border: Border.all(
        color: AppPalette.accent.withValues(alpha: .7),
        width: 1.2,
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        AppText(
          strings.upper(strings.fajrPrayer),
          style: TextStyle(
            color: AppPalette.accent,
            fontSize: size * .78,
            letterSpacing: size * .12,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(width: size * .55),
        AppText(
          DateCopy.hhmm(board.fajrPrayer ?? 0),
          style: TextStyle(
            color: AppPalette.ink,
            fontSize: size * 1.2,
            fontWeight: FontWeight.w500,
            fontFeatures: AppPalette.tabular,
          ),
        ),
      ],
    ),
  );
}
