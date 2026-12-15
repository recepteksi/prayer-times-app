import 'dart:typed_data';

import 'package:prayer_times_tv/domain/background/read_models/background_images_read_model.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';

/// The background photos: a catalog on the site, small previews kept on the
/// device once seen, and the full-size crops of every photo, so they work
/// without the internet. The app
/// itself carries none, so it stays small.
///
/// [catalog] reads the site's list (the last copy offline; empty when there
/// never was one). [preview] gives a photo's preview from the device, or
/// downloads and keeps it; null when it cannot. [save] downloads both
/// full-size crops of a photo unless they are on the device; false when
/// either download fails. [savedIds] names the photos whose crops are both
/// on the device; [saved] reads them (null when they are not there).
/// [clear] deletes every preview and photo except those of the photos
/// `keep`.
abstract interface class BackgroundRepositoryInterface {
  Future<List<BackgroundOptionReadModel>> catalog();

  Future<Uint8List?> preview(BackgroundOptionReadModel option);

  Future<bool> save(BackgroundOptionReadModel option);

  Set<String> savedIds();

  Future<BackgroundImagesReadModel?> saved(String id);

  void clear({Set<String> keep});
}
