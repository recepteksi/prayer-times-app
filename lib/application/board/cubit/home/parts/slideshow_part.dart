import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slide_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slideshow_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/slideshow_rules.dart';

/// The TV's slideshow on the board. It has no timer: the board's one-second
/// tick calls [tick], which asks `SlideshowRules.at` which slide is due and
/// says whether the screen must change. The slide's design is only shown
/// ([apply]), never saved: `settings.json` is not written every few seconds
/// and the chosen design comes back when the show is turned off. It runs on
/// a TV in the times mode; a Quran screen, a phone or an empty show stops it.
/// An open menu holds the slide (its time does not run). [step]: ◂ ▸ go to the
/// previous or next slide, which then gets its full time. A new announcement
/// text jumps to the announcement slide at once (owner: "show on screen"
/// means now). [clockJumped] keeps the slide when the board's clock jumps.
@injectable
class SlideshowPart {
  SlideshowPart();

  late final HomeCubit _home;
  DateTime? _since;
  SlideshowReadModel? _for;
  ScreenDesignEnum? _shown;
  String? _announced;

  void attach(HomeCubit home) => _home = home;

  bool get running => _shown != null;

  BoardSettingsReadModel apply(BoardSettingsReadModel s) {
    final ScreenDesignEnum? d = _shown;
    return d == null ? s : s.copyWith(design: d);
  }

  List<SlideReadModel> _slides(BoardSettingsReadModel s) =>
      !_home.state.board.device.tv || s.design.isQuran
      ? const <SlideReadModel>[]
      : SlideshowRules.playable(
          s.slideshow,
          announcement: s.hasAnnouncement,
          weather: _home.state.board.weather != null,
        );

  bool tick(DateTime prev, DateTime at) {
    final BoardSettingsReadModel s = _home.settings;
    final List<SlideReadModel> slides = _slides(s);
    if (slides.isEmpty) return _stop();
    final DateTime? since = _since;
    if (_for != s.slideshow || since == null) {
      _for = s.slideshow;
      _since = at;
    } else if (_home.state is HomeMenuState) {
      _since = since.add(at.difference(prev));
      return false;
    }
    final String text = s.announcement;
    final bool fresh = _announced != null && text != _announced;
    _announced = text;
    final int news = slides.indexWhere(
      (SlideReadModel x) => x.design == ScreenDesignEnum.announcement,
    );
    if (fresh && text.isNotEmpty && news >= ValueConstants.zero) {
      _since = at.subtract(SlideshowRules.startOf(slides, news));
    }
    final ScreenDesignEnum next =
        slides[SlideshowRules.at(slides, at.difference(_since!))].design;
    if (next == _shown) return false;
    _shown = next;
    return true;
  }

  void clockJumped(Duration by) => _since = _since?.add(by);

  bool step(int by) {
    final List<SlideReadModel> slides = _slides(_home.settings);
    final DateTime? since = _since;
    if (slides.isEmpty || since == null) return false;
    final DateTime now = _home.now;
    final int i = SlideshowRules.at(slides, now.difference(since));
    final int target = (i + by) % slides.length;
    _since = now.subtract(SlideshowRules.startOf(slides, target));
    _shown = slides[target].design;
    return true;
  }

  bool _stop() {
    final bool was = _shown != null;
    _announced = null;
    _shown = null;
    _since = null;
    _for = null;
    return was;
  }
}
