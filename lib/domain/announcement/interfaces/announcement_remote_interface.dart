import 'package:prayer_times_tv/domain/announcement/read_models/announcement_remote_read_model.dart';

/// The site that keeps each TV's announcement for phones to edit
/// (site/api/announce.js). [fetch] gives what it holds for `code`, [send]
/// saves `text` there and gives the new revision; both give null when the
/// site cannot be reached (nothing changes). [pageUrl] is the phone page for
/// `code`, shown on the TV as a QR code.
abstract interface class AnnouncementRemoteInterface {
  Future<AnnouncementRemoteReadModel?> fetch(String code);

  Future<int?> send(String code, String text);

  String pageUrl(String code);
}
