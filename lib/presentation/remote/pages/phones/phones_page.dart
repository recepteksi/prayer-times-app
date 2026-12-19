import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/remote/cubit/phones/phones_cubit.dart';
import 'package:prayer_times_tv/presentation/remote/pages/phones/body/phones_body.dart';

/// The TV's phone screen, over the board (settings menu, TV only): pairing by
/// QR, phones waiting for the owner, paired phones. [open] shows it without a
/// transition (a cheap TV), starts a pairing and completes when it closes;
/// [clock] is the board's clock, the one timer of the app.
class PhonesPage extends StatelessWidget {
  const PhonesPage({required this.clock, super.key});

  final ValueListenable<DateTime> clock;

  static Future<void> open(
    BuildContext context,
    ValueListenable<DateTime> clock,
  ) => Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      pageBuilder: (_, _, _) => PhonesPage(clock: clock),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );

  @override
  Widget build(BuildContext context) => BlocProvider<PhonesCubit>(
    create: (_) => GetIt.instance<PhonesCubit>()..open(),
    child: BlocBuilder<PhonesCubit, PhonesState>(
      builder: (_, PhonesState state) => switch (state) {
        final PhonesShownState shown => PhonesBody(state: shown, clock: clock),
      },
    ),
  );
}
