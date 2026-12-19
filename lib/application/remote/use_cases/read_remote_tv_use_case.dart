import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';

/// This TV's side of the phone link as kept (null: pairing never opened).
@injectable
final class ReadRemoteTvUseCase {
  const ReadRemoteTvUseCase(this._store);

  final RemoteStoreInterface _store;

  RemoteTvReadModel? call() => _store.tv();
}
