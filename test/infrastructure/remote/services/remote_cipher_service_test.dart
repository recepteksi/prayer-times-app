import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_keys_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';
import 'package:prayer_times_tv/infrastructure/remote/services/remote_cipher_service.dart';

final RemoteCipherService _c = RemoteCipherService();
const Map<String, Object?> _msg = <String, Object?>{
  'seq': 1,
  'set': <String, Object?>{'announcement': 'Cuma sohbeti 20:00 — hoş geldiniz'},
};

/// [sealed] with one character changed in its middle.
String _flip(String sealed) {
  final int i = sealed.length ~/ 2;
  final String c = sealed[i] == 'A' ? 'B' : 'A';
  return sealed.replaceRange(i, i + 1, c);
}

void main() {
  test('keys, secrets and ids are random, base64url, of the right length', () {
    final RemoteKeysReadModel a = _c.newKeys();
    final RemoteKeysReadModel b = _c.newKeys();
    expect(a, isNot(b));
    expect(a.secret, isNot(a.key));
    for (final String k in <String>[a.secret, a.key, _c.newSecret()]) {
      expect(k.length, RemoteRules.keyLength);
      expect(k, matches(RegExp(r'^[A-Za-z0-9_-]+$')));
    }
    expect(_c.newId().length, RemoteRules.idLength);
    expect(_c.newId(), isNot(_c.newId()));
    expect(_c.newSecret(), isNot(_c.newSecret()));
  });

  test('the code is the same for one key, different for another', () {
    final RemoteKeysReadModel a = _c.newKeys();
    expect(_c.code(a.key), _c.code(a.key));
    expect(_c.code(a.key).length, RemoteRules.codeLength);
    expect(_c.code(a.key), isNot(_c.code(_c.newKeys().key)));
  });

  group('with a shared secret (a pairing request)', () {
    test('opens with the same secret', () {
      final String secret = _c.newSecret();
      expect(_c.open(_c.seal(_msg, secret: secret), secret: secret), _msg);
    });

    test('the same message seals differently each time', () {
      final String secret = _c.newSecret();
      expect(
        _c.seal(_msg, secret: secret),
        isNot(_c.seal(_msg, secret: secret)),
      );
    });

    test('hides the text from whoever carries it', () {
      final String sealed = _c.seal(_msg, secret: _c.newSecret());
      expect(sealed, isNot(contains('Cuma')));
      expect(
        utf8.decode(
          base64Url.decode(base64Url.normalize(sealed)),
          allowMalformed: true,
        ),
        isNot(contains('Cuma')),
      );
    });

    test('another secret, a changed text or rubbish opens as nothing', () {
      final String secret = _c.newSecret();
      final String sealed = _c.seal(_msg, secret: secret);
      expect(_c.open(sealed, secret: _c.newSecret()), isNull);
      expect(_c.open(_flip(sealed), secret: secret), isNull);
      expect(_c.open(sealed.substring(0, 30), secret: secret), isNull);
      expect(_c.open('not base64 at all!', secret: secret), isNull);
      expect(_c.open('', secret: secret), isNull);
    });

    test('an empty message comes back empty', () {
      final String secret = _c.newSecret();
      expect(
        _c.open(_c.seal(<String, Object?>{}, secret: secret), secret: secret),
        <String, Object?>{},
      );
    });
  });

  group('between a phone and a TV', () {
    final RemoteKeysReadModel tv = _c.newKeys();
    final RemoteKeysReadModel phone = _c.newKeys();

    test('the TV reads what the phone sealed for it, and back', () {
      final String toTv = _c.sealFor(
        _msg,
        mySecret: phone.secret,
        theirKey: tv.key,
      );
      expect(_c.openFrom(toTv, mySecret: tv.secret, theirKey: phone.key), _msg);
      final String toPhone = _c.sealFor(
        _msg,
        mySecret: tv.secret,
        theirKey: phone.key,
      );
      expect(
        _c.openFrom(toPhone, mySecret: phone.secret, theirKey: tv.key),
        _msg,
      );
    });

    test('a third device cannot read it or pass for the phone', () {
      final RemoteKeysReadModel other = _c.newKeys();
      final String toTv = _c.sealFor(
        _msg,
        mySecret: phone.secret,
        theirKey: tv.key,
      );
      expect(
        _c.openFrom(toTv, mySecret: other.secret, theirKey: phone.key),
        isNull,
      );
      final String forged = _c.sealFor(
        _msg,
        mySecret: other.secret,
        theirKey: tv.key,
      );
      expect(
        _c.openFrom(forged, mySecret: tv.secret, theirKey: phone.key),
        isNull,
        reason: 'the TV checks it against the paired phone\'s key',
      );
    });

    test('a changed byte is caught', () {
      final String toTv = _c.sealFor(
        _msg,
        mySecret: phone.secret,
        theirKey: tv.key,
      );
      expect(
        _c.openFrom(_flip(toTv), mySecret: tv.secret, theirKey: phone.key),
        isNull,
      );
    });

    test('the pairing secret alone opens nothing between them', () {
      final String pair = _c.newSecret();
      final String toTv = _c.sealFor(
        _msg,
        mySecret: phone.secret,
        theirKey: tv.key,
      );
      expect(_c.open(toTv, secret: pair), isNull);
    });
  });
}
