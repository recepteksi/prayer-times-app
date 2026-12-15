import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/background/interfaces/background_repository_interface.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_images_read_model.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';

/// The photo in use, read from the device at start; null for the default
/// sky, or when its files are gone (the setting then returns to the sky).
@injectable
final class ReadBackgroundUseCase {
  const ReadBackgroundUseCase(this._backgrounds, this._settings);

  final BackgroundRepositoryInterface _backgrounds;
  final SettingsRepositoryInterface _settings;

  Future<BackgroundImagesReadModel?> call() async {
    final String id = _settings.read().background;
    if (id.isEmpty) return null;
    final BackgroundImagesReadModel? images = await _backgrounds.saved(id);
    if (images == null) {
      _settings.write(
        _settings.read().copyWith(background: CharConstants.empty),
      );
    }
    return images;
  }
}
