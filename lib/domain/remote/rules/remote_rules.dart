import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_link_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_lan_rules.dart';

/// How a phone and a TV find and trust each other through the site.
///
/// The TV's QR is [code]: [version], the TV's id, its public key and the
/// pairing key, joined by dots, and nothing else — not a web address, so only
/// the app (its camera screen, or its paste box) can use it; a phone's own
/// camera shows it as plain text. Before 1.21 the QR was [link], the site's
/// `/pair` page with the same part after `#`, which the page handed to the
/// app as `prayertimes://pair/…`. [parse] reads all of these forms back and is
/// null for anything else. A pairing stays open [pairFor]; a TV
/// with phones asks the site every [checkEvery], every [pairingCheck] while
/// its phone screen is open, and every [hotCheck] for [hotFor] after a phone
/// sent something (someone is using it: the next change comes quickly). A
/// phone that sent a change asks for the TV's report every [followEvery] for
/// at most [followFor], until the TV says it is done. A TV counts as online
/// for [onlineFor] after it asked the site (two turns may be missed or late),
/// and a phone's answer about that is good for as long. At most [maxWaiting] phones wait to be accepted
/// and [maxPhones] are paired. A TV's name on a phone is at most [maxName]
/// characters. [codeOf] makes the [codeLength]-character
/// code both screens show for one phone from its key's digest, so the owner
/// accepts the right phone. The message bodies: [join] (the phone's public
/// key), [set] (a change and its number), [leave] (the phone removed the TV,
/// numbered like a change), [state] (what the TV shows now,
/// with the last change number it applied, its place as a label and, on a
/// network, its local address: [readLan], `RemoteLanRules`) and
/// [gone] (this phone was declined or removed); the `read…` methods are null
/// for a body in another shape.
abstract final class RemoteRules {
  static const String version = 'v1';
  static const String pairPath = '/pair';
  static const String appScheme = 'prayertimes';
  static const String appHost = 'pair';
  static const String appLink = '$appScheme://$appHost/';
  static const Duration pairFor = Duration(minutes: 10);
  static const Duration checkEvery = Duration(minutes: 1);
  static const Duration pairingCheck = Duration(seconds: 5);
  static const Duration hotCheck = Duration(seconds: 5);
  static const Duration hotFor = Duration(minutes: 3);
  static const Duration followEvery = Duration(seconds: 3);
  static const Duration followFor = Duration(minutes: 2);
  static const Duration onlineFor = Duration(seconds: 150);
  static const int maxWaiting = 5;
  static const int maxPhones = 10;
  static const int maxName = 40;
  static const int codeLength = 6;
  static const String codeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static const int idLength = 22;
  static const int keyLength = 43;
  static const int maxText = 4000;

  static final RegExp _base64Url = RegExp(r'^[A-Za-z0-9_-]+$');

  static String link(String site, RemoteLinkReadModel l) =>
      '$site$pairPath#${fragment(l)}';

  static String code(RemoteLinkReadModel l) => fragment(l);

  static String fragment(RemoteLinkReadModel l) =>
      <String>[version, l.tvId, l.tvKey, l.pairKey].join(CharConstants.dot);

  static RemoteLinkReadModel? parse(String text) {
    final String t = text.trim();
    final int hash = t.lastIndexOf('#');
    final String part = hash >= 0
        ? t.substring(hash + 1)
        : t.startsWith(appLink)
        ? t.substring(appLink.length)
        : t;
    final List<String> bits = part.split(CharConstants.dot);
    if (bits.length != 4 || bits[0] != version) return null;
    final bool fits =
        _is(bits[1], idLength) &&
        _is(bits[2], keyLength) &&
        _is(bits[3], keyLength);
    return fits
        ? RemoteLinkReadModel(tvId: bits[1], tvKey: bits[2], pairKey: bits[3])
        : null;
  }

  static bool _is(String s, int length) =>
      s.length == length && _base64Url.hasMatch(s);

  static String codeOf(List<int> digest) => String.fromCharCodes(
    digest
        .take(codeLength)
        .map((int b) => codeAlphabet.codeUnitAt(b % codeAlphabet.length)),
  );

  static Map<String, Object?> join(String key) => <String, Object?>{'key': key};

  static String? readJoin(Map<String, Object?> body) => switch (body['key']) {
    final String key when _is(key, keyLength) => key,
    _ => null,
  };

  static Map<String, Object?> set(int seq, Map<String, Object?> patch) =>
      <String, Object?>{'seq': seq, 'set': patch};

  static ({int seq, Map<String, Object?> patch})? readSet(
    Map<String, Object?> body,
  ) => switch (body) {
    {'seq': final int seq, 'set': final Map<String, Object?> patch}
        when seq > 0 =>
      (seq: seq, patch: patch),
    _ => null,
  };

  static Map<String, Object?> leave(int seq) => <String, Object?>{
    'seq': seq,
    'leave': true,
  };

  static int? readLeave(Map<String, Object?> body) => switch (body) {
    {'seq': final int seq, 'leave': true} when seq > 0 => seq,
    _ => null,
  };

  static Map<String, Object?> state({
    required int applied,
    required Map<String, Object?> settings,
    required String label,
    String lan = CharConstants.empty,
  }) => <String, Object?>{
    'applied': applied,
    'settings': settings,
    'label': label,
    if (lan.isNotEmpty) 'lan': lan,
  };

  static String readLan(Map<String, Object?> body) => switch (body['lan']) {
    final String lan when RemoteLanRules.isAddress(lan) => lan,
    _ => CharConstants.empty,
  };

  static const Map<String, Object?> gone = <String, Object?>{'gone': true};

  static bool readGone(Map<String, Object?> body) => body['gone'] == true;

  static ({int applied, Map<String, Object?> settings, String label})?
  readState(Map<String, Object?> body) => switch (body) {
    {
      'applied': final int applied,
      'settings': final Map<String, Object?> settings,
      'label': final String label,
    } =>
      (applied: applied, settings: settings, label: label),
    _ => null,
  };
}
