import 'package:prayer_times_tv/core/base/base_read_model.dart';

/// A key pair made on this device: the [secret] never leaves it, the public
/// [key] is given to the other side. Both base64url.
final class RemoteKeysReadModel extends BaseReadModel {
  const RemoteKeysReadModel({required this.secret, required this.key});

  final String secret;
  final String key;

  @override
  List<Object?> get props => <Object?>[secret, key];
}
