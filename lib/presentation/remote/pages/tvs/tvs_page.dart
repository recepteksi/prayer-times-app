import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/remote/cubit/tvs/tvs_cubit.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/layout/on_return.dart';
import 'package:prayer_times_tv/presentation/remote/pages/tvs/body/tvs_body.dart';

/// The phone's list of TVs it manages (settings menu on a phone or tablet).
/// [open] shows it; given a [link] (a TV's QR opened in the app) it adds that
/// TV at once, otherwise it asks for every TV's last report; so it does when
/// the app comes back to the front.
class TvsPage extends StatelessWidget {
  const TvsPage({super.key, this.link});

  final String? link;

  static Future<void> open(BuildContext context, {String? link}) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => TvsPage(link: link)),
      );

  @override
  Widget build(BuildContext context) => BlocProvider<TvsCubit>(
    create: (_) {
      final TvsCubit cubit = GetIt.instance<TvsCubit>();
      final String? l = link;
      if (l != null) {
        cubit.link(l);
      } else {
        cubit.refresh();
      }
      return cubit;
    },
    child: BlocBuilder<TvsCubit, TvsState>(
      builder: (BuildContext context, TvsState state) => switch (state) {
        final TvsShownState shown => OnReturn(
          onReturn: context.read<TvsCubit>().refresh,
          child: TvsBody(state: shown),
        ),
      },
    ),
  );
}
