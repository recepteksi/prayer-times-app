import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_phone_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';

/// Takes a paired phone off the TV: from now on its changes are ignored, and
/// it is told so at the next report. False when no such phone is paired.
@injectable
final class RemovePhoneUseCase {
  const RemovePhoneUseCase(this._store);

  final RemoteStoreInterface _store;

  bool call(String phoneId) {
    final RemoteTvReadModel? tv = _store.tv();
    final RemotePhoneReadModel? phone = tv?.phones
        .where((RemotePhoneReadModel p) => p.id == phoneId)
        .firstOrNull;
    if (tv == null || phone == null) return false;
    _store.saveTv(
      tv.copyWith(
        phones: <RemotePhoneReadModel>[
          for (final RemotePhoneReadModel p in tv.phones)
            if (p.id != phoneId) p,
        ],
        gone: <RemotePhoneReadModel>[...tv.gone, phone],
      ),
    );
    return true;
  }
}
