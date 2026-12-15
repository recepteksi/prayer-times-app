import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/background/interfaces/background_repository_interface.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';

/// "Update photos": reads the site's list again and deletes the photos that
/// are no longer on it, except the one in use. Gives the list, whose new
/// photos are then downloaded.
@injectable
final class UpdateBackgroundsUseCase {
  const UpdateBackgroundsUseCase(this._backgrounds, this._settings);

  final BackgroundRepositoryInterface _backgrounds;
  final SettingsRepositoryInterface _settings;

  Future<List<BackgroundOptionReadModel>> call() async {
    final List<BackgroundOptionReadModel> list = await _backgrounds.catalog();
    if (list.isNotEmpty) {
      _backgrounds.clear(
        keep: <String>{
          _settings.read().background,
          for (final BackgroundOptionReadModel o in list) o.id,
        },
      );
    }
    return list;
  }
}
