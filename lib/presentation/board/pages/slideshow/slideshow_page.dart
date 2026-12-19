import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/slideshow/slideshow_cubit.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slideshow_read_model.dart';
import 'package:prayer_times_tv/presentation/board/pages/slideshow/body/slideshow_body.dart';

/// The slideshow editor. On the TV (from the settings menu) it edits the
/// TV's own slides; a paired phone gives the TV's slideshow as [remote] and
/// whether it has an [announcement], and gets the saved slideshow back from
/// [open] (null: left without saving). No transition (a cheap TV).
class SlideshowPage extends StatelessWidget {
  const SlideshowPage({super.key, this.remote, this.announcement});

  final SlideshowReadModel? remote;
  final bool? announcement;

  static Future<SlideshowReadModel?> open(
    BuildContext context, {
    SlideshowReadModel? remote,
    bool? announcement,
  }) => Navigator.of(context).push<SlideshowReadModel>(
    PageRouteBuilder<SlideshowReadModel>(
      pageBuilder: (_, _, _) =>
          SlideshowPage(remote: remote, announcement: announcement),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );

  @override
  Widget build(BuildContext context) => BlocProvider<SlideshowCubit>(
    create: (_) =>
        GetIt.instance<SlideshowCubit>()
          ..open(remote: remote, announcement: announcement),
    child: BlocBuilder<SlideshowCubit, SlideshowState>(
      builder: (_, SlideshowState state) => switch (state) {
        final SlideshowEditState edit => SlideshowBody(state: edit),
      },
    ),
  );
}
