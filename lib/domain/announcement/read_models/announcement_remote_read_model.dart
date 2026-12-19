import 'package:prayer_times_tv/core/base/base_read_model.dart';

/// What the site holds for one TV's code: the announcement [text] (empty =
/// none) and its [rev], counted up by every save, phone or TV; 0 = nothing
/// saved yet.
final class AnnouncementRemoteReadModel extends BaseReadModel {
  const AnnouncementRemoteReadModel({required this.text, required this.rev});

  final String text;
  final int rev;

  @override
  List<Object?> get props => <Object?>[text, rev];
}
