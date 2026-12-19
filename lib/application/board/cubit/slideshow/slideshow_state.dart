part of 'slideshow_cubit.dart';

/// What the slideshow editor shows. [SlideshowEditState]: the draft (`show`,
/// not saved yet), the `selected` slide (null: none), whether an
/// announcement exists (`announcement`, so its screen can be added) and
/// `saved` once [SlideshowCubit.save] kept it.
sealed class SlideshowState extends Equatable {
  const SlideshowState();
}

/// The editor with its draft.
final class SlideshowEditState extends SlideshowState {
  const SlideshowEditState({
    required this.show,
    required this.announcement,
    this.selected,
    this.saved = false,
  });

  final SlideshowReadModel show;
  final bool announcement;
  final int? selected;
  final bool saved;

  bool get full => show.slides.length >= SlideshowRules.maxSlides;

  SlideReadModel? get slide {
    final int? i = selected;
    return i == null || i >= show.slides.length ? null : show.slides[i];
  }

  @override
  List<Object?> get props => <Object?>[show, announcement, selected, saved];
}
