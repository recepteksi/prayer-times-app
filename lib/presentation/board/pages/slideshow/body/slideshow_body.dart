import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/slideshow/slideshow_cubit.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slideshow_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/layout/app_scaffold.dart';
import 'package:prayer_times_tv/presentation/board/pages/slideshow/widgets/slide_detail.dart';
import 'package:prayer_times_tv/presentation/board/pages/slideshow/widgets/slide_label.dart';
import 'package:prayer_times_tv/presentation/board/pages/slideshow/widgets/slide_order.dart';
import 'package:prayer_times_tv/presentation/board/pages/slideshow/widgets/slide_screens.dart';

/// The editor. Wide (a TV, a tablet, a desktop): on the board's 1280×720
/// canvas, the on/off switch, save and back on top and three columns — the
/// screens to add, the order with one round's length, the selected slide —
/// as ChatGPT proposed for a remote (2026-12-19). Narrow (a phone): one
/// scrolling column in the app's touch page, the same parts one under the
/// other. The switch has the focus first. Save keeps the draft and leaves
/// with it; back leaves without saving.
class SlideshowBody extends StatefulWidget {
  const SlideshowBody({required this.state, super.key});

  final SlideshowEditState state;

  @override
  State<SlideshowBody> createState() => _SlideshowBodyState();
}

class _SlideshowBodyState extends State<SlideshowBody> {
  final FocusNode _first = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _first.requestFocus();
    });
  }

  @override
  void dispose() {
    _first.dispose();
    super.dispose();
  }

  void _save(BuildContext context) {
    final SlideshowReadModel show = context.read<SlideshowCubit>().save();
    Navigator.of(context).pop(show);
  }

  @override
  Widget build(BuildContext context) {
    final SlideshowEditState state = widget.state;
    final SlideshowCubit cubit = context.read<SlideshowCubit>();
    final bool wide =
        MediaQuery.sizeOf(context).width >= AppSizes.slideshowWide;
    final AppButtonSizeEnum size = wide
        ? AppButtonSizeEnum.menu
        : AppButtonSizeEnum.touch;
    final List<Widget> top = <Widget>[
      AppButton(
        label: strings.slideshowMenu(state.show.on ? strings.on : strings.off),
        focusNode: _first,
        size: size,
        onPressed: cubit.toggle,
      ),
      AppButton(
        label: strings.slideshowSave,
        size: size,
        onPressed: () => _save(context),
      ),
      AppButton(
        label: strings.back,
        size: size,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
    final Widget note = SlideLabel(
      state.show.on ? strings.slideshowOnNote : strings.slideshowOffNote,
      quiet: true,
    );
    final Widget screens = SlideScreens(state: state, size: size);
    final Widget order = SlideOrder(state: state, size: size);
    final Widget detail = SlideDetail(state: state, size: size);
    if (!wide) {
      return AppScaffold(
        title: strings.slideshowTitle,
        body: FocusTraversalGroup(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            children: <Widget>[
              note,
              for (final Widget b in top)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: b,
                ),
              const SizedBox(height: AppSpacing.section),
              order,
              const SizedBox(height: AppSpacing.section),
              detail,
              const SizedBox(height: AppSpacing.section),
              screens,
            ],
          ),
        ),
      );
    }
    return Material(
      color: AppPalette.background,
      child: SafeArea(
        child: FittedBox(
          child: SizedBox(
            width: AppSizes.canvasWidth,
            height: AppSizes.canvasHeight,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.panelSide),
              child: FocusTraversalGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(child: SlideLabel(strings.slideshowTitle)),
                        for (final Widget b in top)
                          Padding(
                            padding: const EdgeInsets.only(left: AppSpacing.s),
                            child: b,
                          ),
                      ],
                    ),
                    note,
                    const SizedBox(height: AppSpacing.s),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          SizedBox(
                            width: AppSizes.slideScreensWidth,
                            child: SingleChildScrollView(child: screens),
                          ),
                          const SizedBox(width: AppSpacing.panel),
                          Expanded(child: SingleChildScrollView(child: order)),
                          const SizedBox(width: AppSpacing.panel),
                          SizedBox(
                            width: AppSizes.slideDetailWidth,
                            child: SingleChildScrollView(child: detail),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
