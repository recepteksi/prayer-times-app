import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/announcement/rules/announcement_rules.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';

/// The announcement written on the TV, kept within `AnnouncementRules`: a
/// text goes on screen, an empty one takes the announcement away. Paired
/// phones see it at the TV's next report (`PublishRemoteUseCase`).
@injectable
final class SaveAnnouncementUseCase {
  const SaveAnnouncementUseCase(this._settings);

  final SettingsRepositoryInterface _settings;

  BoardSettingsReadModel call(String text) {
    final BoardSettingsReadModel next = _settings.read().withAnnouncement(
      AnnouncementRules.clean(text),
    );
    _settings.write(next);
    return next;
  }
}
