import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/background/interfaces/background_repository_interface.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';

/// A photo's small preview for the picker, kept on the device once fetched.
@injectable
final class LoadBackgroundPreviewUseCase {
  const LoadBackgroundPreviewUseCase(this._backgrounds);

  final BackgroundRepositoryInterface _backgrounds;

  Future<Uint8List?> call(BackgroundOptionReadModel option) =>
      _backgrounds.preview(option);
}
