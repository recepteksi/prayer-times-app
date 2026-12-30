import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_http.dart';

/// Open-Meteo's forecast (api.open-meteo.com): no key and no account, free
/// for non-commercial apps without ads, under 10,000 calls a day; its data is
/// CC BY 4.0, so the weather screen names it. Browsers may read it directly.
/// [fetch] gives the answer's JSON text and throws when offline. Only the
/// town's position is sent, rounded to [_decimals] (about a kilometre), and
/// its time zone, so that the days are the town's own.
@lazySingleton
class OpenMeteoClient {
  static const String _host = 'https://api.open-meteo.com/v1/forecast';
  static const String _userAgent = 'PrayerTimes';
  static const Duration _timeout = Duration(seconds: 15);
  static const int _decimals = 2;

  Future<String> fetch({
    required double latitude,
    required double longitude,
    required String zone,
  }) => PlatformHttp.getText(
    '$_host?latitude=${latitude.toStringAsFixed(_decimals)}'
    '&longitude=${longitude.toStringAsFixed(_decimals)}'
    '&current=temperature_2m,weather_code,is_day'
    '&daily=weather_code,temperature_2m_max,temperature_2m_min,'
    'precipitation_probability_max'
    '&timezone=${Uri.encodeQueryComponent(zone)}&forecast_days=7',
    userAgent: _userAgent,
    timeout: _timeout,
  );
}
