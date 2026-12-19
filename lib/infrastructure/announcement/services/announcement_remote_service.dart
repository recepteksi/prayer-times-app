import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_service.dart';
import 'package:prayer_times_tv/domain/announcement/interfaces/announcement_remote_interface.dart';
import 'package:prayer_times_tv/domain/announcement/read_models/announcement_remote_read_model.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_http.dart';

/// The site's announcement store (site/api/announce.js): `GET ?c=<code>` →
/// `{text, rev}`, `POST {c, text}` → `{rev}`; the phone page is
/// `/duyuru?c=<code>`. [site] is the site's address (same origin on the web);
/// any failure is null: the TV tries again at the next check.
@LazySingleton(as: AnnouncementRemoteInterface)
class AnnouncementRemoteService extends BaseService
    implements AnnouncementRemoteInterface {
  static const String site = String.fromEnvironment(
    'SITE_URL',
    defaultValue: 'https://prayer-times-tv.vercel.app',
  );
  static const String _api = '$site/api/announce';
  static const String _page = '$site/duyuru';
  static const String _agent = 'PrayerTimesTV';
  static const Duration _timeout = Duration(seconds: 20);

  @override
  Future<AnnouncementRemoteReadModel?> fetch(String code) => guardOr(() async {
    final Map<String, Object?> json = _decode(
      await PlatformHttp.getText(
        '$_api?${Uri(queryParameters: <String, String>{'c': code}).query}',
        userAgent: _agent,
        timeout: _timeout,
      ),
    );
    return AnnouncementRemoteReadModel(
      text: json['text']! as String,
      rev: (json['rev']! as num).toInt(),
    );
  }, null);

  @override
  Future<int?> send(String code, String text) => guardOr(
    () async =>
        (_decode(
                  await PlatformHttp.postJson(
                    _api,
                    jsonEncode(<String, String>{'c': code, 'text': text}),
                    userAgent: _agent,
                    timeout: _timeout,
                  ),
                )['rev']!
                as num)
            .toInt(),
    null,
  );

  @override
  String pageUrl(String code) =>
      '$_page?${Uri(queryParameters: <String, String>{'c': code}).query}';

  static Map<String, Object?> _decode(String text) =>
      (jsonDecode(text) as Map<Object?, Object?>).cast<String, Object?>();
}
