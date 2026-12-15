import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/background/interfaces/background_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';

/// The picker's "delete downloaded backgrounds": every preview and photo
/// leaves the device except the photo in use (and its preview), which stays
/// on screen.
@injectable
final class ClearBackgroundsUseCase {
  const ClearBackgroundsUseCase(this._backgrounds, this._settings);

  final BackgroundRepositoryInterface _backgrounds;
  final SettingsRepositoryInterface _settings;

  void call() =>
      _backgrounds.clear(keep: <String>{_settings.read().background});
}
