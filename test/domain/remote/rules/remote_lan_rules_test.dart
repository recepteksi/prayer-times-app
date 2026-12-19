import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/remote/enums/remote_message_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_lan_rules.dart';

void main() {
  const String phone = 'AbCdEfGhIjKlMnOpQrStUv';
  Map<String, Object?> msg({String k = 'set', String b = 'c2VhbGVk'}) =>
      <String, Object?>{'p': phone, 'k': k, 'b': b};

  test('only private network addresses are kept', () {
    expect(RemoteLanRules.isAddress('192.168.1.20:47800'), isTrue);
    expect(RemoteLanRules.isAddress('10.0.0.5:47801'), isTrue);
    expect(RemoteLanRules.isAddress('172.20.3.4:47800'), isTrue);
    expect(RemoteLanRules.isAddress('8.8.8.8:47800'), isFalse);
    expect(RemoteLanRules.isAddress('172.32.0.1:47800'), isFalse);
    expect(RemoteLanRules.isAddress('192.168.1.20'), isFalse);
    expect(RemoteLanRules.isAddress('evil.test:80'), isFalse);
    expect(RemoteLanRules.address('8.8.8.8', 47800), isEmpty);
  });

  test('a change or a leave in the site\'s shape is taken, nothing else', () {
    expect(
      RemoteLanRules.read(msg()),
      const RemoteEnvelopeReadModel(
        phone: phone,
        kind: RemoteMessageEnum.set,
        body: 'c2VhbGVk',
      ),
    );
    expect(RemoteLanRules.read(msg(k: 'leave')), isNotNull);
    expect(
      RemoteLanRules.read(msg(k: 'join')),
      isNull,
      reason: 'pairing only through the site',
    );
    expect(RemoteLanRules.read(msg(b: 'not base64!')), isNull);
    expect(
      RemoteLanRules.read(msg(b: 'a' * (RemoteLanRules.maxBody + 1))),
      isNull,
    );
    expect(RemoteLanRules.read(<String, Object?>{...msg(), 'p': 'x'}), isNull);
    expect(RemoteLanRules.read('text'), isNull);
    expect(RemoteLanRules.read(null), isNull);
  });

  test('what a phone posts reads back the same', () {
    const RemoteEnvelopeReadModel m = RemoteEnvelopeReadModel(
      phone: phone,
      kind: RemoteMessageEnum.set,
      body: 'c2VhbGVk',
    );
    expect(RemoteLanRules.read(RemoteLanRules.map(m)), m);
    expect(
      RemoteLanRules.url('192.168.1.20:47800'),
      'http://192.168.1.20:47800/remote',
    );
  });
}
