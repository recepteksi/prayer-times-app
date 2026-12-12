import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_service.dart';
import 'package:prayer_times_tv/domain/board/interfaces/network_time_interface.dart';
import 'package:prayer_times_tv/domain/board/rules/network_time_rules.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_http.dart';

/// Reads a web server's `Date` header. Outside the browser: Google's
/// connectivity check (tiny, answered everywhere, the address Android itself
/// uses). In the browser: our own site (same origin, so the header can be
/// read).
@LazySingleton(as: NetworkTimeInterface)
class NetworkTimeService extends BaseService implements NetworkTimeInterface {
  static const String timeUrl = kIsWeb
      ? '/app/version.json'
      : 'https://www.google.com/generate_204';

  @override
  Future<Duration?> offset() => guardOr<Duration?>(() async {
    final DateTime sent = DateTime.now();
    final String date = await PlatformHttp.serverDate(
      timeUrl,
      timeout: NetworkTimeRules.timeout,
    );
    final DateTime received = DateTime.now();
    final DateTime? server = NetworkTimeRules.parseHttpDate(date);
    if (server == null) return null;
    return NetworkTimeRules.offset(
      server: server,
      sent: sent,
      received: received,
    );
  }, null);
}
