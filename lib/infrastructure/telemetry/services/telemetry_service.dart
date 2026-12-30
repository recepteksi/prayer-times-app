import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_service.dart';
import 'package:prayer_times_tv/domain/telemetry/interfaces/telemetry_interface.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_channel.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_http.dart';

/// The ping to the site's log (site/api/t.js). [pingUrl] is the site's
/// endpoint (same origin on the web); empty turns the ping off in a build.
/// Offline or any answer: nothing to do. A TV that updates itself adds why its
/// screen went dark (`ScreenLog.kt`); a Google Play copy answers with nothing.
@LazySingleton(as: TelemetryInterface)
class TelemetryService extends BaseService implements TelemetryInterface {
  static const String pingUrl = String.fromEnvironment(
    'PING_URL',
    defaultValue: kIsWeb
        ? '/api/t'
        : 'https://prayer-times-tv.vercel.app/api/t',
  );
  static const Duration _timeout = Duration(seconds: 20);

  @override
  Future<void> ping({
    required bool firstOpen,
    required String installId,
    required String version,
    required String place,
    required String design,
    required String colors,
    required String font,
  }) async {
    if (pingUrl.isEmpty) return;
    final String query = Uri(
      queryParameters: <String, String>{
        'e': firstOpen ? 'app_open' : 'ping',
        'install': installId,
        'v': version,
        'place': place,
        'design': design,
        'colors': colors,
        'font': font,
        'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
        ...await _screenReport(),
      },
    ).query;
    await guardOr<String?>(
      () => PlatformHttp.getText(
        '$pingUrl?$query',
        userAgent: 'PrayerTimesTV/$version',
        timeout: _timeout,
      ),
      null,
    );
  }

  Future<Map<String, String>> _screenReport() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const <String, String>{};
    }
    return guardOr(
      () async =>
          await PlatformChannel.channel.invokeMapMethod<String, String>(
            'screenReport',
          ) ??
          const <String, String>{},
      const <String, String>{},
    );
  }
}
