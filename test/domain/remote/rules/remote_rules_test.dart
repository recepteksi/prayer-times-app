import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_link_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

const RemoteLinkReadModel _link = RemoteLinkReadModel(
  tvId: 'AAAAAAAAAAAAAAAAAAAAAA',
  tvKey: 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQ',
  pairKey: '0123456789-_0123456789-_0123456789-_0123456',
);

void main() {
  group('the pairing link', () {
    test('the secret part sits after # so no server ever receives it', () {
      final String link = RemoteRules.link('https://site.example', _link);
      expect(link, startsWith('https://site.example/pair#v1.'));
      expect(Uri.parse(link).path, '/pair');
      expect(Uri.parse(link).query, isEmpty);
      expect(Uri.parse(link).fragment, RemoteRules.fragment(_link));
    });

    test('the QR holds only the app\'s code, no web address', () {
      final String code = RemoteRules.code(_link);
      expect(code, startsWith('v1.'));
      expect(code, isNot(contains('://')));
      expect(Uri.parse(code).hasScheme, isFalse);
      expect(RemoteRules.parse(code), _link);
    });

    test('reads back from the site link, the app link and the bare part', () {
      final String fragment = RemoteRules.fragment(_link);
      for (final String text in <String>[
        RemoteRules.link('https://prayer-times-tv.vercel.app', _link),
        'prayertimes://pair/$fragment',
        fragment,
        '  $fragment\n',
      ]) {
        expect(RemoteRules.parse(text), _link, reason: text);
      }
    });

    test('anything else is not a link', () {
      final String fragment = RemoteRules.fragment(_link);
      for (final String text in <String>[
        '',
        'https://prayer-times-tv.vercel.app/pair',
        'https://example.com/#hello',
        fragment.replaceFirst('v1.', 'v2.'),
        '$fragment.extra',
        fragment.substring(0, fragment.length - 1),
        fragment.replaceFirst('AAAA', 'A+/A'),
        'v1...',
        'prayertimes://pair/',
      ]) {
        expect(RemoteRules.parse(text), isNull, reason: text);
      }
    });
  });

  group('the code both screens show', () {
    test('is short, readable and the same for the same key digest', () {
      final List<int> digest = List<int>.generate(32, (int i) => i * 37);
      final String code = RemoteRules.codeOf(digest);
      expect(code.length, RemoteRules.codeLength);
      expect(code, isNot(matches(RegExp('[01OIL]'))));
      expect(RemoteRules.codeOf(digest), code);
      expect(RemoteRules.codeOf(digest.reversed.toList()), isNot(code));
    });
  });

  group('message bodies', () {
    test('a join carries a public key, nothing else counts', () {
      expect(RemoteRules.readJoin(RemoteRules.join(_link.tvKey)), _link.tvKey);
      expect(RemoteRules.readJoin(<String, Object?>{'key': 'short'}), isNull);
      expect(RemoteRules.readJoin(<String, Object?>{'key': 42}), isNull);
      expect(RemoteRules.readJoin(<String, Object?>{}), isNull);
    });

    test('a change carries its number and the settings', () {
      final Map<String, Object?> patch = <String, Object?>{
        'colors': 'navyGold',
      };
      expect(RemoteRules.readSet(RemoteRules.set(3, patch)), (
        seq: 3,
        patch: patch,
      ));
      expect(RemoteRules.readSet(RemoteRules.set(0, patch)), isNull);
      expect(
        RemoteRules.readSet(<String, Object?>{'seq': '3', 'set': patch}),
        isNull,
      );
      expect(
        RemoteRules.readSet(<String, Object?>{'seq': 3, 'set': 'x'}),
        isNull,
      );
    });

    test('leaving carries its number', () {
      expect(RemoteRules.readLeave(RemoteRules.leave(7)), 7);
      expect(RemoteRules.readLeave(RemoteRules.leave(0)), isNull);
      expect(
        RemoteRules.readLeave(RemoteRules.set(7, <String, Object?>{})),
        isNull,
      );
      expect(
        RemoteRules.readLeave(<String, Object?>{'seq': 7, 'leave': 'yes'}),
        isNull,
      );
    });

    test('a state carries settings, label and the last change applied', () {
      final Map<String, Object?> body = RemoteRules.state(
        applied: 4,
        settings: <String, Object?>{'font': 'standard'},
        label: 'PENDİK, İSTANBUL',
      );
      final ({int applied, Map<String, Object?> settings, String label})? back =
          RemoteRules.readState(body);
      expect(back?.applied, 4);
      expect(back?.settings, <String, Object?>{'font': 'standard'});
      expect(back?.label, 'PENDİK, İSTANBUL');
      expect(RemoteRules.readGone(body), isFalse);
      expect(RemoteRules.readGone(RemoteRules.gone), isTrue);
      expect(RemoteRules.readState(RemoteRules.gone), isNull);
    });
  });
}
