import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/announcement_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/section_label.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/board_header.dart';

/// The TV's announcement: the usual header (place, date, clock, countdown to
/// the next prayer) and under a "DUYURU" hairline label the text, as large
/// as it fits. The six times are left out: the board's other designs show
/// them.
List<Widget> announcementLayout(Board b) => [
  Positioned(left: 20, right: 20, top: 12, child: BoardHeader(b)),
  Positioned(
    left: 60,
    right: 60,
    top: 172,
    child: SectionLabel(strings.designAnnouncement, size: 20),
  ),
  Positioned(
    left: 60,
    right: 60,
    top: 214,
    bottom: 36,
    child: AnnouncementText(b.announcement),
  ),
];
