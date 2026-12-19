import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/passage_view.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/section_label.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/reading_footer.dart';

/// The verse screen ([verse]) or the hadith screen: the whole screen is the
/// day's text (owner 2026-12-19: a slide must change all of the screen, not
/// only the middle) — its label at the top, the text as large as it fits,
/// and only a slim [ReadingFooter] with the date, the countdown and the
/// clock. No header band and no prayer tiles: the times screens show those.
List<Widget> readingLayout(Board b, {required bool verse}) {
  final d = b.daily;
  final passage = verse ? d?.verse : d?.hadith;
  return [
    Positioned(
      left: 80,
      right: 80,
      top: 44,
      child: SectionLabel(
        verse ? strings.verseOfDay : strings.hadithOfDay,
        size: 22,
      ),
    ),
    if (passage != null)
      Positioned(
        left: 70,
        right: 70,
        top: 104,
        bottom: 132,
        child: PassageView(passage, textSize: 52),
      ),
    Positioned(left: 40, right: 40, bottom: 26, child: ReadingFooter(b)),
  ];
}
