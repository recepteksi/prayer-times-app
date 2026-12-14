import 'dart:typed_data';

import 'package:prayer_times_tv/core/base/base_read_model.dart';

/// The chosen photo's two saved crops: [landscape] for a wide screen,
/// [portrait] for an upright one (JPEG bytes). Equal by [id] only, so a
/// state holding it is compared without walking the bytes.
final class BackgroundImagesReadModel extends BaseReadModel {
  const BackgroundImagesReadModel({
    required this.id,
    required this.landscape,
    required this.portrait,
  });

  final String id;
  final Uint8List landscape;
  final Uint8List portrait;

  @override
  List<Object?> get props => <Object?>[id];
}
