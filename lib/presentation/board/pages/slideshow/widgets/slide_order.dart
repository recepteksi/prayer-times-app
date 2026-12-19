import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/slideshow/slideshow_cubit.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slide_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/slideshow_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/screen_design_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/board/pages/slideshow/widgets/slide_label.dart';

/// The order the slides show in, with one round's length; a press selects a
/// slide (marked ✓) for the detail column. Empty: a hint to add a screen.
/// [time] writes a length as "10 sn", "1 dk" or "1 dk 10 sn".
class SlideOrder extends StatelessWidget {
  const SlideOrder({required this.state, required this.size, super.key});

  final SlideshowEditState state;
  final AppButtonSizeEnum size;

  static const int _perMinute = 60;

  static String time(int seconds) => seconds < _perMinute
      ? strings.slideshowSeconds(seconds)
      : seconds % _perMinute == ValueConstants.zero
      ? strings.slideshowMinutesOnly(seconds ~/ _perMinute)
      : strings.slideshowMinutes(seconds ~/ _perMinute, seconds % _perMinute);

  @override
  Widget build(BuildContext context) {
    final SlideshowCubit cubit = context.read<SlideshowCubit>();
    final List<SlideReadModel> slides = state.show.slides;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SlideLabel(
          slides.isEmpty
              ? strings.slideshowOrder
              : <String>[
                  strings.slideshowOrder,
                  strings.slideshowRound(
                    time(SlideshowRules.total(slides).inSeconds),
                  ),
                ].join(CharConstants.middotSpaced),
        ),
        if (slides.isEmpty) SlideLabel(strings.slideshowEmpty, quiet: true),
        for (final (int i, SlideReadModel s) in slides.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: AppButton(
              size: size,
              label: _mark(
                strings.slideshowRow(
                  i + ValueConstants.one,
                  screenDesignCopy(s.design),
                  time(s.seconds),
                ),
                i == state.selected,
              ),
              onPressed: () => cubit.select(i),
            ),
          ),
      ],
    );
  }

  static String _mark(String label, bool on) =>
      on ? strings.slideshowMarked(label) : label;
}
