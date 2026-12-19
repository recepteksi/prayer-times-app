import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/announcement_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/section_label.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/reading_footer.dart';

/// The TV's announcement, like the verse and hadith screens: a "DUYURU"
/// hairline label at the top, the text as large as it fits, and the slim
/// [ReadingFooter] (date, countdown, clock). No header band and no prayer
/// tiles, so on a slideshow the whole screen changes.
List<Widget> announcementLayout(Board b) => [
  Positioned(
    left: 80,
    right: 80,
    top: 44,
    child: SectionLabel(strings.designAnnouncement, size: 22),
  ),
  Positioned(
    left: 70,
    right: 70,
    top: 104,
    bottom: 132,
    child: AnnouncementText(b.announcement),
  ),
  Positioned(left: 40, right: 40, bottom: 26, child: ReadingFooter(b)),
];
