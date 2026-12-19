import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/announcement/interfaces/announcement_remote_interface.dart';
import 'package:prayer_times_tv/domain/announcement/rules/announcement_rules.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';

/// Phones may edit this TV's announcement (`on`: a new code, so a phone that
/// had the old one is shut out, and the TV's text waits to be sent to it) or
/// no longer (no code: the TV stops asking the site). [pageUrl] is the
/// phone page for `code`.
@injectable
final class LinkPhonesUseCase {
  const LinkPhonesUseCase(this._settings, this._remote);

  final SettingsRepositoryInterface _settings;
  final AnnouncementRemoteInterface _remote;

  BoardSettingsReadModel call({required bool on}) {
    final BoardSettingsReadModel s = _settings.read();
    final BoardSettingsReadModel next = s.copyWith(
      announceCode: on ? AnnouncementRules.newCode() : CharConstants.empty,
      announceRev: 0,
      announcePending: on && s.hasAnnouncement,
    );
    _settings.write(next);
    return next;
  }

  String pageUrl(String code) => _remote.pageUrl(code);
}
