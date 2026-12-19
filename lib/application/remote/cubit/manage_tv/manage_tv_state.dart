part of 'manage_tv_cubit.dart';

/// What the phone's manage screen shows. It has one thing to show,
/// [ManageTvShownState].
sealed class ManageTvState extends Equatable {
  const ManageTvState();
}

/// The [tv] as the phone knows it (null: not on this phone any more), whether
/// it is being asked for its last report ([refreshing]), and whether the last
/// change could not be sent ([failed]).
final class ManageTvShownState extends ManageTvState {
  const ManageTvShownState({
    this.tv,
    this.refreshing = false,
    this.failed = false,
  });

  final LinkedTvReadModel? tv;
  final bool refreshing;
  final bool failed;

  @override
  List<Object?> get props => <Object?>[tv, refreshing, failed];
}
