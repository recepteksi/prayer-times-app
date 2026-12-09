import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/string_lists.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';

class CountdownInline extends StatelessWidget {
  const CountdownInline(this.b, {super.key, required this.size});

  final Board b;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = b;
    final entered = s.justEntered != null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        AppText(
          entered
              ? strings.prayerStarted(strings.upper(s.justEntered!))
              : strings.untilPrayer(strings.upper(s.nextName)),
          style: TextStyle(
            color: entered ? AppPalette.accent : AppPalette.muted,
            fontSize: size * .7,
            letterSpacing: size * .2,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (!entered) ...[
          SizedBox(width: size * .6),
          RepaintBoundary(
            child: ValueListenableBuilder<DateTime>(
              valueListenable: b.clock,
              builder: (_, now, _) {
                var left = s.next.difference(now);
                if (left.isNegative) left = Duration.zero;
                final h = left.inHours,
                    m = left.inMinutes % 60,
                    sec = left.inSeconds % 60;
                String t(int n) => n.toString().padLeft(2, '0');
                return AppText(
                  '${t(h)}:${t(m)}:${t(sec)}',
                  style: TextStyle(
                    color: AppPalette.ink,
                    fontSize: size * 1.25,
                    fontWeight: FontWeight.w300,
                    fontFeatures: AppPalette.tabular,
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
