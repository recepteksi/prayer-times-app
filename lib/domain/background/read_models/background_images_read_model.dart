import 'dart:typed_data';

import 'package:prayer_times_tv/core/base/base_read_model.dart';

/// The chosen photo's two saved crops: [landscape] for a wide screen,
/// [portrait] for an upright one (JPEG bytes).
final class BackgroundImagesReadModel extends BaseReadModel {
  const BackgroundImagesReadModel({
    required this.landscape,
    required this.portrait,
  });

  final Uint8List landscape;
  final Uint8List portrait;

  @override
  List<Object?> get props => <Object?>[landscape, portrait];
}
