import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';

/// The short way on the same network (`RemoteLanRules`). On the TV, [open]
/// starts listening (true when it listens) and hands every message that
/// fits to `heard`; [address] is where phones reach it now (empty: not
/// listening, or no private network address); [close] stops. On a phone,
/// [send] posts a sealed message straight to a TV's address (false: not
/// reached, the site carries it instead). Nothing on the web.
abstract interface class RemoteLanInterface {
  Future<bool> open(void Function(RemoteEnvelopeReadModel message) heard);

  Future<String> address();

  Future<void> close();

  Future<bool> send(String address, RemoteEnvelopeReadModel message);
}
