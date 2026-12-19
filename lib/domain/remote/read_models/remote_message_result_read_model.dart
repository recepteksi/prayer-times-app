import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';

/// What one phone message did to the TV: its side after the message ([tv]),
/// the settings a paired phone changed ([patch], empty for none) and whether a
/// new phone asked to be paired ([joined]).
final class RemoteMessageResultReadModel extends BaseReadModel {
  const RemoteMessageResultReadModel({
    required this.tv,
    this.patch = const <String, Object?>{},
    this.joined = false,
  });

  final RemoteTvReadModel tv;
  final Map<String, Object?> patch;
  final bool joined;

  @override
  List<Object?> get props => <Object?>[tv, patch, joined];
}
