import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/update/interfaces/update_interface.dart';
import 'package:prayer_times_tv/domain/update/read_models/update_check_read_model.dart';

/// Looks for a newer version (installing it when there is one) and keeps the
/// morning-prayer rule update.json publishes, which "Otomatik" follows even
/// offline.
@injectable
final class CheckAppUpdateUseCase {
  const CheckAppUpdateUseCase(this._update, this._settings);

  final UpdateInterface _update;
  final SettingsRepositoryInterface _settings;

  Future<UpdateCheckReadModel> call({required bool force}) async {
    final UpdateCheckReadModel result = await _update.check(force: force);
    if (result.fajrRule case final rule?) {
      _settings.write(_settings.read().copyWith(fajrRemote: rule));
    }
    return result;
  }
}
