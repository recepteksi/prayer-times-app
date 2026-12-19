import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';

/// Ends pairing: the QR's key stops working and phones still waiting are
/// dropped (they can scan again). Paired phones stay.
@injectable
final class ClosePairingUseCase {
  const ClosePairingUseCase(this._store);

  final RemoteStoreInterface _store;

  void call() {
    final RemoteTvReadModel? tv = _store.tv();
    if (tv != null) _store.saveTv(tv.copyWith(closePairing: true));
  }
}
