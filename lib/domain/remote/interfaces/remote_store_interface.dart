import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';

/// The link's keys on this device, in its private storage: a TV keeps its own
/// side ([tv]; null until pairing first opens), a phone the TVs it manages
/// ([tvs]). Unreadable storage reads as nothing.
abstract interface class RemoteStoreInterface {
  RemoteTvReadModel? tv();

  void saveTv(RemoteTvReadModel tv);

  List<LinkedTvReadModel> tvs();

  void saveTvs(List<LinkedTvReadModel> tvs);
}
