import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/upright/upright_balanced.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/upright/upright_classic.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/upright/upright_clock.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/upright/upright_mihrab.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/upright/upright_simple.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/upright/upright_timeline.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/upright/upright_verse.dart';

/// A times design on the upright canvas (a phone; 720 wide, as tall as the
/// screen allows). Each keeps the character of its TV layout, so a swipe is
/// a visible change, and fills the height: the times stand at the bottom,
/// the rest shares what is left.
class PortraitTimesLayout extends StatelessWidget {
  const PortraitTimesLayout(this.design, this.b, {super.key});

  final ScreenDesignEnum design;
  final Board b;

  @override
  Widget build(BuildContext context) => switch (design) {
    ScreenDesignEnum.balanced => UprightBalanced(b),
    ScreenDesignEnum.verse => UprightVerse(b),
    ScreenDesignEnum.ayah => UprightVerse(b, hadith: false),
    ScreenDesignEnum.hadith => UprightVerse(b, verse: false),
    ScreenDesignEnum.clock => UprightClock(b),
    ScreenDesignEnum.mihrab => UprightMihrab(b),
    ScreenDesignEnum.timeline => UprightTimeline(b),
    ScreenDesignEnum.simple => UprightSimple(b),
    _ => UprightClassic(b),
  };
}
