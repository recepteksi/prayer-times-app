import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/slideshow/slideshow_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slide_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/slideshow_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/screen_design_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/board/pages/slideshow/widgets/slide_label.dart';
import 'package:prayer_times_tv/presentation/board/pages/slideshow/widgets/slide_order.dart';

/// The selected slide: its screen, the offered durations (the chosen one
/// marked ✓), move up / down and remove. Nothing selected: a hint. An
/// announcement slide without a text says it waits for one, a weather slide
/// that it needs the internet.
class SlideDetail extends StatelessWidget {
  const SlideDetail({required this.state, required this.size, super.key});

  final SlideshowEditState state;
  final AppButtonSizeEnum size;

  @override
  Widget build(BuildContext context) {
    final SlideshowCubit cubit = context.read<SlideshowCubit>();
    final SlideReadModel? slide = state.slide;
    if (slide == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SlideLabel(strings.slideshowSelected),
          SlideLabel(strings.slideshowPick, quiet: true),
        ],
      );
    }
    final List<(String, VoidCallback)> actions = <(String, VoidCallback)>[
      (strings.slideshowUp, () => cubit.move(ValueConstants.minusOne)),
      (strings.slideshowDown, () => cubit.move(ValueConstants.one)),
      (strings.slideshowRemove, cubit.remove),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SlideLabel(strings.slideshowSelected),
        SlideLabel(screenDesignCopy(slide.design), quiet: true),
        if (slide.design == ScreenDesignEnum.announcement &&
            !state.announcement)
          SlideLabel(strings.slideshowNeedsText, quiet: true),
        if (slide.design == ScreenDesignEnum.weather)
          SlideLabel(strings.slideshowNeedsForecast, quiet: true),
        SlideLabel(strings.slideshowDuration),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final int s in SlideshowRules.seconds)
              AppButton(
                size: AppButtonSizeEnum.choice,
                label: s == slide.seconds
                    ? strings.slideshowMarked(SlideOrder.time(s))
                    : SlideOrder.time(s),
                onPressed: () => cubit.setSeconds(s),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.l),
        for (final (String label, VoidCallback act) in actions)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: AppButton(label: label, size: size, onPressed: act),
          ),
      ],
    );
  }
}
