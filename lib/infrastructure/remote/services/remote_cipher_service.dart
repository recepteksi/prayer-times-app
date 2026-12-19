import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:pinenacl/digests.dart';
import 'package:pinenacl/x25519.dart';
import 'package:prayer_times_tv/core/base/base_service.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_cipher_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_keys_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// NaCl, pure Dart (pinenacl): X25519 key pairs, `Box` (X25519 +
/// XSalsa20-Poly1305) between a device's secret and the other side's public
/// key, `SecretBox` for one shared secret. Every sealed message carries a
/// fresh random nonce. Random bytes come from the system's secure generator;
/// nothing secret is built into the app. Texts are base64url without padding.
@LazySingleton(as: RemoteCipherInterface)
class RemoteCipherService extends BaseService implements RemoteCipherInterface {
  static const int _secretBytes = 32;
  static const int _idBytes = 16;

  @override
  RemoteKeysReadModel newKeys() {
    final PrivateKey secret = PrivateKey.generate();
    return RemoteKeysReadModel(
      secret: _text(secret.asTypedList),
      key: _text(secret.publicKey.asTypedList),
    );
  }

  @override
  String newSecret() => _text(PineNaClUtils.randombytes(_secretBytes));

  @override
  String newId() => _text(PineNaClUtils.randombytes(_idBytes));

  @override
  String code(String key) =>
      RemoteRules.codeOf(Hash.sha256(Uint8List.fromList(_bytes(key))));

  @override
  String seal(Map<String, Object?> message, {required String secret}) =>
      _text(SecretBox(_bytes(secret)).encrypt(_json(message)).asTypedList);

  @override
  Map<String, Object?>? open(String sealed, {required String secret}) =>
      guardSyncOr(
        () => _map(
          SecretBox(_bytes(secret))
              .decrypt(EncryptedMessage.fromList(_bytes(sealed))),
        ),
        null,
      );

  @override
  String sealFor(
    Map<String, Object?> message, {
    required String mySecret,
    required String theirKey,
  }) => _text(_box(mySecret, theirKey).encrypt(_json(message)).asTypedList);

  @override
  Map<String, Object?>? openFrom(
    String sealed, {
    required String mySecret,
    required String theirKey,
  }) => guardSyncOr(
    () => _map(
      _box(
        mySecret,
        theirKey,
      ).decrypt(EncryptedMessage.fromList(_bytes(sealed))),
    ),
    null,
  );

  static Box _box(String mySecret, String theirKey) => Box(
    myPrivateKey: PrivateKey(_bytes(mySecret)),
    theirPublicKey: PublicKey(_bytes(theirKey)),
  );

  static Uint8List _json(Map<String, Object?> message) =>
      Uint8List.fromList(utf8.encode(jsonEncode(message)));

  static Map<String, Object?>? _map(List<int> bytes) =>
      switch (jsonDecode(utf8.decode(bytes))) {
        final Map<String, Object?> m => m,
        _ => null,
      };

  static String _text(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', CharConstants.empty);

  static Uint8List _bytes(String text) =>
      base64Url.decode(base64Url.normalize(text));
}
