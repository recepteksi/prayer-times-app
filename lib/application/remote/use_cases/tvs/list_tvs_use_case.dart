import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';

/// The TVs this phone manages, in the order they were added.
@injectable
final class ListTvsUseCase {
  const ListTvsUseCase(this._store);

  final RemoteStoreInterface _store;

  List<LinkedTvReadModel> call() => _store.tvs();
}
