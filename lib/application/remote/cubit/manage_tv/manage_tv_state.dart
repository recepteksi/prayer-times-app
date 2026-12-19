part of 'manage_tv_cubit.dart';

/// What the phone's manage screen shows. It has one thing to show,
/// [ManageTvShownState].
sealed class ManageTvState extends Equatable {
  const ManageTvState();
}

/// The [tv] as the phone knows it (null: not on this phone any more), whether
/// it is being asked for its last report ([refreshing]), whether the last
/// change could not be sent ([failed]), and what the owner's last Refresh
/// found ([heard]: true = the TV's report came, false = the site could not
/// be reached; [asked] counts the taps so each one is answered).
final class ManageTvShownState extends ManageTvState {
  const ManageTvShownState({
    this.tv,
    this.refreshing = false,
    this.failed = false,
    this.heard,
    this.asked = ValueConstants.zero,
  });

  final LinkedTvReadModel? tv;
  final bool refreshing;
  final bool failed;
  final bool? heard;
  final int asked;

  @override
  List<Object?> get props => <Object?>[tv, refreshing, failed, heard, asked];
}
