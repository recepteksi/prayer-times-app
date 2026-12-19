import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_lan_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_lan_rules.dart';

/// The TV's ear on its own network (`RemoteLanRules`): [keep] listens while
/// the TV has phones (`on`) and stops when it has none; [address] is where
/// its phones reach it (looked up again every [_lookAgain], so a new address
/// from the router is told to them). Messages wait in [hasMail] until the
/// board's next turn [takeAll]s them — at most `RemoteLanRules.maxHeard`.
@lazySingleton
final class ListenLanUseCase {
  ListenLanUseCase(this._lan);

  static const Duration _lookAgain = Duration(minutes: 10);

  final RemoteLanInterface _lan;
  final List<RemoteEnvelopeReadModel> _heard = <RemoteEnvelopeReadModel>[];
  String address = CharConstants.empty;
  bool _open = false;
  DateTime? _lookedAt;

  bool get hasMail => _heard.isNotEmpty;

  Future<void> keep({required bool on, required DateTime now}) async {
    if (!on) {
      if (_open) await _lan.close();
      _open = false;
      address = CharConstants.empty;
      return;
    }
    if (!_open) {
      _open = await _lan.open(_hear);
      _lookedAt = null;
    }
    final DateTime? looked = _lookedAt;
    if (_open && (looked == null || !now.isBefore(looked.add(_lookAgain)))) {
      _lookedAt = now;
      address = await _lan.address();
    }
  }

  void _hear(RemoteEnvelopeReadModel m) {
    if (_heard.length < RemoteLanRules.maxHeard) _heard.add(m);
  }

  List<RemoteEnvelopeReadModel> takeAll() {
    final List<RemoteEnvelopeReadModel> all = List.of(_heard);
    _heard.clear();
    return all;
  }
}
