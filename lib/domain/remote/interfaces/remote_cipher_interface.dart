import 'package:prayer_times_tv/domain/remote/read_models/remote_keys_read_model.dart';

/// The encryption between a TV and its phones: a JSON map in, a base64url
/// text out (keys are base64url too). [newKeys], [newSecret] (32 random bytes) and [newId] (16) are
/// made on this device. [code] is the short code shown for a public key.
/// [seal] and [open] use one shared secret (a pairing request); [sealFor] and
/// [openFrom] use this device's secret and the other side's public key, so
/// only that pair can read a message and each knows who wrote it. Opening a
/// text that was changed, sealed with other keys or not a JSON map is null.
abstract interface class RemoteCipherInterface {
  RemoteKeysReadModel newKeys();

  String newSecret();

  String newId();

  String code(String key);

  String seal(Map<String, Object?> message, {required String secret});

  Map<String, Object?>? open(String sealed, {required String secret});

  String sealFor(
    Map<String, Object?> message, {
    required String mySecret,
    required String theirKey,
  });

  Map<String, Object?>? openFrom(
    String sealed, {
    required String mySecret,
    required String theirKey,
  });
}
