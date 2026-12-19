import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/slideshow/slideshow_cubit.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/rules/slideshow_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/screen_design_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/board/pages/slideshow/widgets/slide_label.dart';

/// "Screens to add": one button per screen a slide can be; a press puts it
/// at the end of the order. When the show is full a note says so instead.
class SlideScreens extends StatelessWidget {
  const SlideScreens({required this.state, required this.size, super.key});

  final SlideshowEditState state;
  final AppButtonSizeEnum size;

  @override
  Widget build(BuildContext context) {
    final SlideshowCubit cubit = context.read<SlideshowCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SlideLabel(strings.slideshowScreens),
        if (state.full)
          SlideLabel(
            strings.slideshowFull(SlideshowRules.maxSlides),
            quiet: true,
          )
        else
          for (final ScreenDesignEnum d in SlideshowRules.designs(
            announcement: state.announcement,
          ))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: AppButton(
                label: screenDesignCopy(d),
                size: size,
                onPressed: () => cubit.add(d),
              ),
            ),
      ],
    );
  }
}
