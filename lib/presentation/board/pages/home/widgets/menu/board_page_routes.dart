import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/board/enums/board_page_enum.dart';
import 'package:prayer_times_tv/presentation/board/pages/announcement/announcement_page.dart';
import 'package:prayer_times_tv/presentation/board/pages/slideshow/slideshow_page.dart';
import 'package:prayer_times_tv/presentation/remote/pages/phones/phones_page.dart';
import 'package:prayer_times_tv/presentation/remote/pages/tvs/tvs_page.dart';

/// Opens a page the settings menu offers over the board, and completes when
/// it closes; the phone page ticks on the board's `clock`.
abstract final class BoardPageRoutes {
  static Future<void> open(
    BuildContext context,
    BoardPageEnum page,
    ValueListenable<DateTime> clock,
  ) => switch (page) {
    BoardPageEnum.announcement => AnnouncementPage.open(context),
    BoardPageEnum.slideshow => SlideshowPage.open(context),
    BoardPageEnum.phones => PhonesPage.open(context, clock),
    BoardPageEnum.tvs => TvsPage.open(context),
  };
}
