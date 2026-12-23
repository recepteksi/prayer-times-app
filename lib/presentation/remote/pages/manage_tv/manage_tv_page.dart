import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/remote/cubit/manage_tv/manage_tv_cubit.dart';
import 'package:prayer_times_tv/domain/remote/enums/tv_presence_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/layout/on_return.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/body/manage_tv_body.dart';

/// The phone's screen for one paired TV: what the TV last reported, and every
/// setting the phone may change on it (announcement, look, place, Quran).
/// Each Refresh tap is answered with a short note: the TV's state came, it
/// is offline (the state is an older one), or the site could not be reached. The
/// TV is asked for again when the app comes back to the front.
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
        final ManageTvShownState shown = state as ManageTvShownState;
        final bool offline =
            shown.tv?.presenceAt(DateTime.now()) == TvPresenceEnum.offline;
        final String note = shown.heard != true
            ? strings.tvNotHeard
            : offline
            ? strings.tvOffline
            : strings.tvHeard;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: AppText(note)));
      },
      builder: (BuildContext context, ManageTvState state) => switch (state) {
        final ManageTvShownState shown => OnReturn(
          onReturn: () => context.read<ManageTvCubit>().start(tvId),
          child: ManageTvBody(state: shown),
        ),
      },
    ),
  );
}
