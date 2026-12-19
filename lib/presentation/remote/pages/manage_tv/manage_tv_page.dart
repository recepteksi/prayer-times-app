import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/remote/cubit/manage_tv/manage_tv_cubit.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/body/manage_tv_body.dart';

/// The phone's screen for one paired TV: what the TV last reported, and every
/// setting the phone may change on it (announcement, look, place, Quran).
/// Each Refresh tap is answered with a short note: the TV's state came, or
/// the TV could not be reached.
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
    child: BlocConsumer<ManageTvCubit, ManageTvState>(
      listenWhen: (ManageTvState a, ManageTvState b) =>
          b is ManageTvShownState &&
          b.heard != null &&
          (a is! ManageTvShownState || a.asked != b.asked),
      listener: (BuildContext context, ManageTvState state) {
        final bool heard = (state as ManageTvShownState).heard ?? false;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: AppText(heard ? strings.tvHeard : strings.tvNotHeard),
            ),
          );
      },
      builder: (_, ManageTvState state) => switch (state) {
        final ManageTvShownState shown => ManageTvBody(state: shown),
      },
    ),
  );
}
