import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_phone_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// The owner's answer on the TV to a phone that asked to be paired: accepted,
/// it may change the TV (up to `RemoteRules.maxPhones`); declined, it is told
/// so at the next report. False when no such phone waits.
@injectable
final class AnswerPhoneUseCase {
  const AnswerPhoneUseCase(this._store);

  final RemoteStoreInterface _store;

  bool call(String phoneId, {required bool accept}) {
    final RemoteTvReadModel? tv = _store.tv();
    final RemotePhoneReadModel? phone = tv?.waiting
        .where((RemotePhoneReadModel p) => p.id == phoneId)
        .firstOrNull;
    if (tv == null || phone == null) return false;
    final bool room = tv.phones.length < RemoteRules.maxPhones;
    _store.saveTv(
      tv.copyWith(
        waiting: <RemotePhoneReadModel>[
          for (final RemotePhoneReadModel p in tv.waiting)
            if (p.id != phoneId) p,
        ],
        phones: accept && room
            ? <RemotePhoneReadModel>[...tv.phones, phone]
            : tv.phones,
        gone: accept && room
            ? tv.gone
            : <RemotePhoneReadModel>[...tv.gone, phone],
      ),
    );
    return true;
  }
}
