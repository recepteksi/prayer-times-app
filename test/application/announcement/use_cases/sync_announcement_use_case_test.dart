import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/application/announcement/use_cases/link_phones_use_case.dart';
import 'package:prayer_times_tv/application/announcement/use_cases/save_announcement_use_case.dart';
import 'package:prayer_times_tv/application/announcement/use_cases/sync_announcement_use_case.dart';
import 'package:prayer_times_tv/domain/announcement/interfaces/announcement_remote_interface.dart';
import 'package:prayer_times_tv/domain/announcement/read_models/announcement_remote_read_model.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';

/// The site in memory; [online] false = it cannot be reached.
final class _Site implements AnnouncementRemoteInterface {
  final Map<String, AnnouncementRemoteReadModel> held =
      <String, AnnouncementRemoteReadModel>{};
  bool online = true;
  int asked = 0;

  @override
  Future<AnnouncementRemoteReadModel?> fetch(String code) async {
    asked++;
    if (!online) return null;
    return held[code] ?? const AnnouncementRemoteReadModel(text: '', rev: 0);
  }

  @override
  Future<int?> send(String code, String text) async {
    if (!online) return null;
    final int rev = (held[code]?.rev ?? 0) + 1;
    held[code] = AnnouncementRemoteReadModel(text: text, rev: rev);
    return rev;
  }

  /// A phone saves `text` on the site's page.
  void phone(String code, String text) => held[code] =
      AnnouncementRemoteReadModel(text: text, rev: (held[code]?.rev ?? 0) + 1);

  @override
  String pageUrl(String code) => 'https://site/duyuru?c=$code';
}

final class _Settings implements SettingsRepositoryInterface {
  BoardSettingsReadModel s = BoardSettingsReadModel.defaults;

  @override
  BoardSettingsReadModel read() => s;

  @override
  void write(BoardSettingsReadModel settings) => s = settings;
}

void main() {
  late _Site site;
  late _Settings settings;
  late SyncAnnouncementUseCase sync;
  late SaveAnnouncementUseCase save;
  late LinkPhonesUseCase link;

  setUp(() {
    site = _Site();
    settings = _Settings();
    sync = SyncAnnouncementUseCase(settings, site);
    save = SaveAnnouncementUseCase(settings);
    link = LinkPhonesUseCase(settings, site);
  });

  test('a TV without phones never asks the site', () async {
    save('Kermes');
    expect(await sync(force: true), isFalse);
    expect(site.asked, 0);
    expect(settings.s.announcePending, isFalse);
  });

  test(
    "the TV's text reaches the site; a phone's edit reaches the TV",
    () async {
      save('Kermes cumartesi');
      link(on: true);
      final String code = settings.s.announceCode;
      expect(settings.s.announcePending, isTrue);
      expect(await sync(force: true), isFalse);
      expect(site.held[code]?.text, 'Kermes cumartesi');
      expect(settings.s.announcePending, isFalse);
      expect(settings.s.announceRev, 1);

      expect(await sync(force: true), isFalse, reason: 'nothing new');
      settings.s = settings.s.withDesign(ScreenDesignEnum.clock);
      site.phone(code, 'Kermes pazar günü');
      expect(await sync(), isFalse, reason: 'not due yet');
      expect(await sync(force: true), isTrue);
      expect(settings.s.announcement, 'Kermes pazar günü');
      expect(
        settings.s.design,
        ScreenDesignEnum.announcement,
        reason: "a phone's new text goes on screen",
      );

      site.phone(code, '');
      expect(await sync(force: true), isTrue);
      expect(settings.s.hasAnnouncement, isFalse);
      expect(settings.s.design, BoardSettingsReadModel.defaults.timesDesign);
    },
  );

  test('offline, a TV edit waits and wins when the site is back', () async {
    link(on: true);
    final String code = settings.s.announceCode;
    site.phone(code, 'eski');
    site.online = false;
    save('yeni');
    expect(await sync(force: true), isFalse);
    expect(settings.s.announcePending, isTrue);
    site.online = true;
    expect(await sync(force: true), isFalse);
    expect(site.held[code]?.text, 'yeni');
    expect(settings.s.announcement, 'yeni');
  });

  test('a new code shuts the old one out; phones off stops asking', () async {
    link(on: true);
    final String old = settings.s.announceCode;
    link(on: true);
    expect(settings.s.announceCode, isNot(old));
    site.phone(old, 'yabancı');
    expect(await sync(force: true), isFalse);
    expect(settings.s.hasAnnouncement, isFalse);
    link(on: false);
    final int asked = site.asked;
    expect(await sync(force: true), isFalse);
    expect(site.asked, asked);
  });
}
