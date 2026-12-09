import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';

/// Keeps a changed choice across power cycles.
@injectable
final class SaveSettingsUseCase {
  const SaveSettingsUseCase(this._settings);

  final SettingsRepositoryInterface _settings;

  void call(BoardSettingsReadModel settings) => _settings.write(settings);
}
