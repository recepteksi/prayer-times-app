import 'package:prayer_times_tv/core/base/base_read_model.dart';

/// What the site holds for a phone about its TV: the TV's last report,
/// [sealed] for that phone (null: none yet), and how long ago the TV last
/// asked for its messages ([seenAgo]; negative: never, null: not told).
final class RemoteReportReadModel extends BaseReadModel {
  const RemoteReportReadModel({this.sealed, this.seenAgo});

  final String? sealed;
  final Duration? seenAgo;

  @override
  List<Object?> get props => <Object?>[sealed, seenAgo];
}
