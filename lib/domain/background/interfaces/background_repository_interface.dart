import 'dart:typed_data';

import 'package:prayer_times_tv/domain/background/read_models/background_images_read_model.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';

/// The background photos: a catalog on the site, small previews kept on the
/// device once seen, and the full-size crops of the photo in use. The app
/// itself carries none, so it stays small.
///
/// [catalog] reads the site's list (the last copy offline; empty when there
/// never was one). [preview] gives a photo's preview from the device, or
/// downloads and keeps it; null when it cannot. [save] downloads both
/// full-size crops of a photo and drops those of any other; false when
/// either download fails, keeping nothing half. [saved] reads the crops of
/// a saved photo; null when they are not on the device. [clear] deletes
/// every preview and photo except those of the photo `keep` (the one in
/// use; empty = keep none).
abstract interface class BackgroundRepositoryInterface {
  Future<List<BackgroundOptionReadModel>> catalog();

  Future<Uint8List?> preview(BackgroundOptionReadModel option);

  Future<bool> save(BackgroundOptionReadModel option);

  BackgroundImagesReadModel? saved(String id);

  void clear({String keep});
}
