import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/background/interfaces/background_repository_interface.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_images_read_model.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';

/// Puts a photo behind the board: takes its full-size crops from the
/// device, or downloads them, then
/// remembers it. Null `option` goes back to the default sky (the saved photo
/// is deleted, the previews stay). Gives the crops, or null when the
/// download failed (the setting then stays as it was).
@injectable
final class ChooseBackgroundUseCase {
  const ChooseBackgroundUseCase(this._backgrounds, this._settings);

  final BackgroundRepositoryInterface _backgrounds;
  final SettingsRepositoryInterface _settings;

  Future<BackgroundImagesReadModel?> call(
    BackgroundOptionReadModel? option,
  ) async {
    if (option == null) {
      _settings.write(
        _settings.read().copyWith(background: CharConstants.empty),
      );
      return null;
    }
    if (!await _backgrounds.save(option)) return null;
    final BackgroundImagesReadModel? images = await _backgrounds.saved(
      option.id,
    );
    if (images != null) {
      _settings.write(_settings.read().copyWith(background: option.id));
    }
    return images;
  }
}
