import 'dart:convert';

import 'package:prayer_times_tv/domain/board/rules/board_clock_rules.dart';
import 'package:prayer_times_tv/infrastructure/network/open_meteo_client.dart';

/// Open-Meteo's answer for a week from the board's today, counting the calls.
final class FakeForecast implements OpenMeteoClient {
  int calls = 0;

  @override
  Future<String> fetch({
    required double latitude,
    required double longitude,
    required String zone,
  }) async {
    calls++;
    final DateTime now = BoardClockRules.turkey(DateTime.now());
    return jsonEncode(<String, Object?>{
      'current': <String, Object?>{
        'temperature_2m': -11.6,
        'weather_code': 2,
        'is_day': 0,
      },
      'daily': <String, Object?>{
        'time': <String>[
          for (int i = 0; i < 7; i++)
            DateTime.utc(
              now.year,
              now.month,
              now.day + i,
            ).toIso8601String().substring(0, 10),
        ],
        'weather_code': <int>[2, 3, 45, 51, 61, 71, 95],
        'temperature_2m_max': <double>[-10, 12, 14, 15.6, 40.2, 0, 3],
        'temperature_2m_min': <double>[-14.5, 4.6, 6, 10.4, 21, -8, -3],
        'precipitation_probability_max': <int?>[100, 0, 3, 37, 90, 100, null],
      },
    });
  }
}
