import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/settings/use_cases/read_settings_use_case.dart';
import 'package:prayer_times_tv/application/settings/use_cases/save_settings_use_case.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slide_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slideshow_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/slideshow_rules.dart';

part 'slideshow_state.dart';

/// The slideshow editor: a draft of the TV's slides that [save] keeps. On the
/// TV it edits this device's settings; a paired phone opens it with the TV's
/// slideshow ([open] with `remote`) and sends the saved draft itself. [add]
/// puts a screen at the end (selected, [SlideshowRules.defaultSeconds]; it
/// never turns the show on: only [toggle] does, owner 2026-12-19);
/// [select], [setSeconds], [move] (one place up or down) and [remove] act on
/// the selected slide; [toggle] turns the show on or off. Nothing reaches the
/// board before [save].
@injectable
class SlideshowCubit extends Cubit<SlideshowState> {
  SlideshowCubit(this._read, this._save)
    : super(
        const SlideshowEditState(
          show: SlideshowReadModel.off,
          announcement: false,
        ),
      );

  final ReadSettingsUseCase _read;
  final SaveSettingsUseCase _save;
  bool _remote = false;

  SlideshowEditState get _s => state as SlideshowEditState;

  void open({SlideshowReadModel? remote, bool? announcement}) {
    final BoardSettingsReadModel s = _read();
    _remote = remote != null;
    emit(
      SlideshowEditState(
        show: remote ?? s.slideshow,
        announcement: announcement ?? s.hasAnnouncement,
      ),
    );
  }

  void _draft(List<SlideReadModel> slides, {int? selected, bool? on}) => emit(
    SlideshowEditState(
      show: SlideshowReadModel(on: on ?? _s.show.on, slides: slides),
      announcement: _s.announcement,
      selected: selected,
    ),
  );

  void toggle() =>
      _draft(_s.show.slides, selected: _s.selected, on: !_s.show.on);

  void add(ScreenDesignEnum design) {
    if (_s.full) return;
    final List<SlideReadModel> next = <SlideReadModel>[
      ..._s.show.slides,
      SlideReadModel(design, SlideshowRules.defaultSeconds),
    ];
    _draft(next, selected: next.length - ValueConstants.one);
  }

  void select(int index) => _draft(_s.show.slides, selected: index);

  void setSeconds(int seconds) {
    final int? i = _s.selected;
    if (i == null || _s.slide == null) return;
    final List<SlideReadModel> next = <SlideReadModel>[..._s.show.slides];
    next[i] = next[i].withSeconds(seconds);
    _draft(next, selected: i);
  }

  void move(int by) {
    final int? i = _s.selected;
    final int to = (i ?? ValueConstants.zero) + by;
    if (i == null || to < ValueConstants.zero || to >= _s.show.slides.length) {
      return;
    }
    final List<SlideReadModel> next = <SlideReadModel>[..._s.show.slides];
    next.insert(to, next.removeAt(i));
    _draft(next, selected: to);
  }

  void remove() {
    final int? i = _s.selected;
    if (i == null || _s.slide == null) return;
    final List<SlideReadModel> next = <SlideReadModel>[..._s.show.slides]
      ..removeAt(i);
    _draft(
      next,
      selected: next.isEmpty
          ? null
          : i.clamp(ValueConstants.zero, next.length - ValueConstants.one),
    );
  }

  SlideshowReadModel save() {
    final SlideshowReadModel show = _s.show;
    if (!_remote) _save(_read().copyWith(slideshow: show));
    emit(
      SlideshowEditState(
        show: show,
        announcement: _s.announcement,
        selected: _s.selected,
        saved: true,
      ),
    );
    return show;
  }
}
