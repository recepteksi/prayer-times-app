import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/background/interfaces/background_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';

/// The picker's "delete downloaded backgrounds": every preview and photo
/// leaves the device, and the board goes back to the default sky.
@injectable
final class ClearBackgroundsUseCase {
  const ClearBackgroundsUseCase(this._backgrounds, this._settings);

  final BackgroundRepositoryInterface _backgrounds;
  final SettingsRepositoryInterface _settings;

  void call() {
    _backgrounds.clear();
    _settings.write(_settings.read().copyWith(background: CharConstants.empty));
  }
}
