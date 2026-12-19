import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slide_read_model.dart';

/// The TV's slideshow: while [on], the board shows [slides] one after the
/// other, each for its own seconds, round and round. [off] = none yet.
final class SlideshowReadModel extends BaseReadModel {
  const SlideshowReadModel({
    this.on = false,
    this.slides = const <SlideReadModel>[],
  });

  static const SlideshowReadModel off = SlideshowReadModel();

  final bool on;
  final List<SlideReadModel> slides;

  @override
  List<Object?> get props => <Object?>[on, slides];
}
