import 'package:prayer_times_tv/domain/remote/interfaces/remote_lan_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_link_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_report_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// The site, in memory, as site/api/remote.js behaves: it carries sealed
/// messages, checks the TV's token, and can read none of them. [online] false
/// = unreachable; [log] keeps everything it ever carried, as an operator of
/// the site could.
final class FakeSite implements RemoteMailboxInterface {
  final Map<String, String> tokens = <String, String>{};
  final Map<String, List<RemoteEnvelopeReadModel>> inbox =
      <String, List<RemoteEnvelopeReadModel>>{};
  final Map<String, String> states = <String, String>{};
  final List<String> log = <String>[];
  bool online = true;

  /// How long ago the TV last took its messages, as the site would tell.
  Duration? seenAgo = Duration.zero;
  int takes = 0;

  /// The local network the TVs and phones of this test share.
  final FakeLan lan = FakeLan();

  @override
  String pairLink(RemoteLinkReadModel link) => RemoteRules.code(link);

  @override
  Future<bool> register(String tvId, String token) async {
    if (!online) return false;
    final String? had = tokens[tvId];
    if (had != null && had != token) return false;
    tokens[tvId] = token;
    return true;
  }

  @override
  Future<bool> send(String tvId, RemoteEnvelopeReadModel message) async {
    if (!online || !tokens.containsKey(tvId)) return false;
    log.add(message.body);
    (inbox[tvId] ??= <RemoteEnvelopeReadModel>[]).add(message);
    return true;
  }

  @override
  Future<List<RemoteEnvelopeReadModel>?> take(String tvId, String token) async {
    takes++;
    if (!online || tokens[tvId] != token) return null;
    return inbox.remove(tvId) ?? <RemoteEnvelopeReadModel>[];
  }

  @override
  Future<bool> publish(
    String tvId,
    String token,
    Map<String, String> sealed,
  ) async {
    if (!online || tokens[tvId] != token) return false;
    log.addAll(sealed.values);
    for (final MapEntry<String, String> e in sealed.entries) {
      states['$tvId/${e.key}'] = e.value;
    }
    return true;
  }

  @override
  Future<RemoteReportReadModel?> state(String tvId, String phoneId) async {
    if (!online) return null;
    final String? sealed = states['$tvId/$phoneId'];
    return RemoteReportReadModel(
      sealed: sealed,
      seenAgo: sealed == null ? null : seenAgo,
    );
  }
}

/// One device's private storage, in memory.
final class FakeStore implements RemoteStoreInterface {
  RemoteTvReadModel? kept;
  List<LinkedTvReadModel> linked = <LinkedTvReadModel>[];

  @override
  RemoteTvReadModel? tv() => kept;

  @override
  void saveTv(RemoteTvReadModel tv) => kept = tv;

  @override
  List<LinkedTvReadModel> tvs() => linked;

  @override
  void saveTvs(List<LinkedTvReadModel> tvs) => linked = tvs;
}

/// The local network of one test: a TV that [open]s listens at [address]
/// while [up]; a phone's [send] to that address reaches it at once. [up]
/// false (default) = no shared network: everything goes through the site.
final class FakeLan implements RemoteLanInterface {
  static const String at = '192.168.1.20:47800';
  bool up = false;
  int sent = 0;
  void Function(RemoteEnvelopeReadModel message)? _heard;

  @override
  Future<bool> open(
    void Function(RemoteEnvelopeReadModel message) heard,
  ) async {
    if (!up) return false;
    _heard = heard;
    return true;
  }

  @override
  Future<String> address() async => up && _heard != null ? at : '';

  @override
  Future<void> close() async => _heard = null;

  @override
  Future<bool> send(String address, RemoteEnvelopeReadModel message) async {
    final void Function(RemoteEnvelopeReadModel)? heard = _heard;
    if (!up || address != at || heard == null) return false;
    sent++;
    heard(message);
    return true;
  }
}
