import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_link_read_model.dart';

/// The site that carries sealed messages between a TV and its phones and
/// reads none of them. [pairLink] is what the TV's QR holds
/// (the app's own pairing code, `RemoteRules.code`). A TV
/// [register]s its id with a token, [take]s the messages phones [send] it,
/// oldest first (null: the site could not be reached; a message the site
/// holds in another shape is left out) and [publish]es one sealed state per
/// phone, which that phone reads with [state] (null: none, or unreachable).
abstract interface class RemoteMailboxInterface {
  String pairLink(RemoteLinkReadModel link);

  Future<bool> register(String tvId, String token);

  Future<bool> send(String tvId, RemoteEnvelopeReadModel message);

  Future<List<RemoteEnvelopeReadModel>?> take(String tvId, String token);

  Future<bool> publish(String tvId, String token, Map<String, String> states);

  Future<String?> state(String tvId, String phoneId);
}
