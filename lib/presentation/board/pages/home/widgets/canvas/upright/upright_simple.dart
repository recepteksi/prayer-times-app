import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/date_block.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/inline_countdown.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/passage_card.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/times/times_row.dart';

/// "Sade", upright: calm and centred, the prayer of the day between the clock and
/// the plain times in two rows.
class UprightSimple extends StatelessWidget {
  const UprightSimple(this.b, {super.key});

  static const int _perRow = 3;

  final Board b;

  @override
  Widget build(BuildContext context) {
    final dua = b.daily?.prayer;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 28, 12, 20),
      child: Column(
        children: [
          DateBlock(b, size: 30, align: CrossAxisAlignment.center),
          const SizedBox(height: 12),
          Clock(b, size: 160, weight: FontWeight.w200),
          const SizedBox(height: 14),
          inlineCountdown(b, size: 32, center: true),
          const SizedBox(height: 26),
          Expanded(
            child: dua == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: PassageCard(
                      label: strings.prayerOfDay,
                      passage: dua,
                      textSize: 38,
                      card: false,
                    ),
                  ),
          ),
          const SizedBox(height: 56),
          TimesRow(b, to: _perRow),
          const SizedBox(height: 16),
          TimesRow(b, from: _perRow),
        ],
      ),
    );
  }
}
