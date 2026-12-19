import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/announcement/announcement_cubit.dart';
import 'package:prayer_times_tv/presentation/board/pages/announcement/body/announcement_body.dart';

/// The TV's announcement editor, over the board (opened from the settings
/// menu, TV only). [open] shows it without a transition (a cheap TV) and
/// completes when it closes.
class AnnouncementPage extends StatelessWidget {
  const AnnouncementPage({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push<void>(
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => const AnnouncementPage(),
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        ),
      );

  @override
  Widget build(BuildContext context) => BlocProvider<AnnouncementCubit>(
    create: (_) => GetIt.instance<AnnouncementCubit>(),
    child: BlocBuilder<AnnouncementCubit, AnnouncementState>(
      builder: (_, AnnouncementState state) => switch (state) {
        final AnnouncementEditState edit => AnnouncementBody(state: edit),
      },
    ),
  );
}
