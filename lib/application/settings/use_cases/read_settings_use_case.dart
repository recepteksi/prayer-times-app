import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';

/// The owner's choices as stored on the TV.
@injectable
final class ReadSettingsUseCase {
  const ReadSettingsUseCase(this._settings);

  final SettingsRepositoryInterface _settings;

  BoardSettingsReadModel call() => _settings.read();
}
