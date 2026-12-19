import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/announcement/interfaces/announcement_remote_interface.dart';
import 'package:prayer_times_tv/domain/announcement/read_models/announcement_remote_read_model.dart';
import 'package:prayer_times_tv/domain/announcement/rules/announcement_rules.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';

/// Keeps a phone-linked TV's announcement and the site's the same, at most
/// every `AnnouncementRules.checkEvery` (`force`: now, after an edit on the
/// TV). A text written on the TV and not yet sent goes to the site; otherwise
/// a newer revision on the site (a phone's edit) replaces the TV's and goes
/// on screen. True when the site's text changed the board. Offline or a TV
/// without a code: nothing happens.
@lazySingleton
final class SyncAnnouncementUseCase {
  SyncAnnouncementUseCase(this._settings, this._remote);

  final SettingsRepositoryInterface _settings;
  final AnnouncementRemoteInterface _remote;
  DateTime _nextAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _running = false;

  Future<bool> call({bool force = false}) async {
    final String code = _settings.read().announceCode;
    final DateTime now = DateTime.now();
    if (code.isEmpty || _running || (!force && now.isBefore(_nextAt))) {
      return false;
    }
    _nextAt = now.add(AnnouncementRules.checkEvery);
    _running = true;
    try {
      return await _sync(code);
    } finally {
      _running = false;
    }
  }

  Future<bool> _sync(String code) async {
    final BoardSettingsReadModel s = _settings.read();
    if (s.announcePending) {
      final int? rev = await _remote.send(code, s.announcement);
      final BoardSettingsReadModel latest = _settings.read();
      if (rev != null &&
          latest.announceCode == code &&
          latest.announcement == s.announcement) {
        _settings.write(
          latest.copyWith(announceRev: rev, announcePending: false),
        );
      }
      return false;
    }
    final AnnouncementRemoteReadModel? site = await _remote.fetch(code);
    final BoardSettingsReadModel latest = _settings.read();
    if (site == null ||
        site.rev <= latest.announceRev ||
        latest.announceCode != code ||
        latest.announcePending) {
      return false;
    }
    final bool changed = site.text != latest.announcement;
    _settings.write(
      (changed ? latest.withAnnouncement(site.text) : latest).copyWith(
        announceRev: site.rev,
      ),
    );
    return changed;
  }
}
