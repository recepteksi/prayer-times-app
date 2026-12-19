import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';

/// One slide of the slideshow: a screen [design] shown for [seconds].
final class SlideReadModel extends BaseReadModel {
  const SlideReadModel(this.design, this.seconds);

  final ScreenDesignEnum design;
  final int seconds;

  SlideReadModel withSeconds(int next) => SlideReadModel(design, next);

  @override
  List<Object?> get props => <Object?>[design, seconds];
}
