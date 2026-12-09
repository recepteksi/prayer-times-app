import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_service.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_http.dart';

/// The App Store's newest version of an app, from Apple's public lookup
/// (`itunes.apple.com/lookup?bundleId=…&country=…`, no key; Apple caches it
/// for up to a day, so a new version shows up a little after its release).
/// [newest] is null when the lookup fails or the app is not (yet) in that
/// country's store; `mac` asks for the Mac App Store copy (one App Store
/// record can hold the iPhone and the Mac app, each with its own version); [parse] reads the answer: the version name and the
/// App Store page that the update button opens.
@lazySingleton
class AppStoreLookupService extends BaseService {
  const AppStoreLookupService();

  static const String _lookup = 'https://itunes.apple.com/lookup';
  static const String _userAgent = 'PrayerTimes';
  static const Duration _timeout = Duration(seconds: 15);
  static const String _results = 'results';
  static const String _version = 'version';
  static const String _page = 'trackViewUrl';
  static const String _macEntity = 'macSoftware';

  Future<({String version, String url})?> newest(
    String bundleId,
    String country, {
    required bool mac,
  }) => guardOr(
    () async => parse(
      await PlatformHttp.getText(
        Uri.parse(_lookup)
            .replace(
              queryParameters: <String, String>{
                'bundleId': bundleId,
                'country': country,
                if (mac) 'entity': _macEntity,
              },
            )
            .toString(),
        userAgent: _userAgent,
        timeout: _timeout,
      ),
    ),
    null,
  );

  static ({String version, String url})? parse(String json) {
    final Object? body = jsonDecode(json);
    if (body is! Map<String, Object?>) return null;
    final Object? results = body[_results];
    if (results is! List<Object?> || results.isEmpty) return null;
    final Object? app = results.first;
    if (app is! Map<String, Object?>) return null;
    final Object? version = app[_version];
    final Object? url = app[_page];
    if (version is! String || url is! String) return null;
    return (version: version, url: url);
  }
}
