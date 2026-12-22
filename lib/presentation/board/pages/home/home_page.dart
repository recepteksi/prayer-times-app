import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/body/home_body.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/frame/use_watcher.dart';

/// The board — the app's only page. Creates the [HomeCubit], starts it, and
/// rebuilds the body on every state.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<HomeCubit>(
    create: (_) => GetIt.instance<HomeCubit>()..start(),
    child: BlocBuilder<HomeCubit, HomeState>(
      builder: (BuildContext context, HomeState state) => UseWatcher(
        onUse: context.read<HomeCubit>().night.used,
        child: HomeBody(state: state),
      ),
    ),
  );
}
