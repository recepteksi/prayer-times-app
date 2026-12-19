import 'package:prayer_times_tv/core/base/base_read_model.dart';

/// What a TV found at the site: the settings its paired phones changed
/// ([patch], in `settings.json`'s shape; empty when none), and whether a phone
/// asked to be paired ([joined]).
final class RemoteInboxReadModel extends BaseReadModel {
  const RemoteInboxReadModel({
    this.patch = const <String, Object?>{},
    this.joined = false,
  });

  static const RemoteInboxReadModel empty = RemoteInboxReadModel();

  final Map<String, Object?> patch;
  final bool joined;

  bool get hasPatch => patch.isNotEmpty;

  @override
  List<Object?> get props => <Object?>[patch, joined];
}
