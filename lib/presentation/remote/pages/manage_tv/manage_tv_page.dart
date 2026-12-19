import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/remote/cubit/manage_tv/manage_tv_cubit.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/body/manage_tv_body.dart';

/// The phone's screen for one paired TV: what the TV last reported, and every
/// setting the phone may change on it (announcement, look, place, Quran).
class ManageTvPage extends StatelessWidget {
  const ManageTvPage({required this.tvId, super.key});

  final String tvId;

  static Future<void> open(BuildContext context, String tvId) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => ManageTvPage(tvId: tvId)),
      );

  @override
  Widget build(BuildContext context) => BlocProvider<ManageTvCubit>(
    create: (_) => GetIt.instance<ManageTvCubit>()..start(tvId),
    child: BlocBuilder<ManageTvCubit, ManageTvState>(
      builder: (_, ManageTvState state) => switch (state) {
        final ManageTvShownState shown => ManageTvBody(state: shown),
      },
    ),
  );
}
