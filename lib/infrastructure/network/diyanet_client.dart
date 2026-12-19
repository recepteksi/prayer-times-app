import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/domain/times/rules/times_rules.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_http.dart';

/// Talking to namazvakitleri.diyanet.gov.tr: places and yearly tables. Pure
/// Dart, so `tool/` scripts use it too; the web version goes through the
/// site's proxy.
///
/// Every fetch throws when offline or when Diyanet's answer is incomplete
/// (fewer than [_minProvinces] provinces, no district, under [_minDays] days);
/// the repositories turn that into a `Failure`. [parseYearlyTable] reads the
/// day and year numbers of each row's first cell only, so it does not depend
/// on the page's language, and rejects a table with a gap or reordering.
/// [tableJson] is the JSON stored on the device (and bundled) for one place
/// and year.
@lazySingleton
class DiyanetClient {
  static const String host = 'https://namazvakitleri.diyanet.gov.tr';
  static const String _userAgent =
      'Mozilla/5.0 (Linux; Android TV) PrayerTimesTV';
  static const Duration _listTimeout = Duration(seconds: 10);
  static const Duration _pageTimeout = Duration(seconds: 30);
  static const int _minProvinces = 70;
  static const int _minDays = 300;
  static const int _cells = 8;
  static const int _firstTime = 2;

  Future<String> _get(String pathAndQuery, Duration timeout) =>
      PlatformHttp.getText(
        PlatformHttp.diyanetUrl(host, pathAndQuery),
        userAgent: _userAgent,
        timeout: timeout,
      );

  Future<List<ProvinceEntity>> fetchProvinces() async {
    final Map<String, Object?> json = (jsonDecode(
      await _get(
        '/tr-TR/home/GetRegList?ChangeType=country&CountryId=2&Culture=tr-TR',
        _listTimeout,
      ),
    ) as Map<Object?, Object?>).cast<String, Object?>();
    final List<ProvinceEntity> out = <ProvinceEntity>[
      for (final Object? s in json['StateList']! as List<Object?>)
        if (s case final Map<Object?, Object?> row)
          ProvinceEntity(
            diyanetId: int.parse('${row['SehirID']}'),
            name: '${row['SehirAdi']}',
          ),
    ];
    if (out.length < _minProvinces) {
      throw const FormatException('Province list incomplete');
    }
    return out;
  }

  Future<List<PlaceEntity>> fetchDistricts(ProvinceEntity province) async {
    final Map<String, Object?> json = (jsonDecode(
      await _get(
        '/tr-TR/home/GetRegList?ChangeType=state&CountryId=2&StateId=${province.diyanetId}&Culture=tr-TR',
        _listTimeout,
      ),
    ) as Map<Object?, Object?>).cast<String, Object?>();
    final List<PlaceEntity> out = <PlaceEntity>[
      for (final Object? r
          in (json['StateRegionList'] as List<Object?>?) ?? const <Object?>[])
        if (r case final Map<Object?, Object?> row)
          PlaceEntity(
            diyanetId: int.parse('${row['IlceID']}'),
            district: '${row['IlceAdi']}',
            province: province.name,
          ),
    ];
    if (out.isEmpty) throw const FormatException('No districts');
    return out;
  }

  Future<List<Map<String, Object>>> fetchYearlyTable(PlaceEntity place) async {
    final List<Map<String, Object>> days = parseYearlyTable(
      await _get('/tr-TR/${place.diyanetId}', _pageTimeout),
    );
    if (days.length < _minDays) {
      throw const FormatException('Yearly table not found');
    }
    return days;
  }

  static List<Map<String, Object>> parseYearlyTable(String html) {
    final int start = html.indexOf('table-caption-yearly');
    if (start < ValueConstants.zero) return const <Map<String, Object>>[];
    final Iterable<RegExpMatch> rows = RegExp(
      r'<tr[^>]*>(.*?)</tr>',
      dotAll: true,
    ).allMatches(html.substring(start));
    final RegExp cell = RegExp(r'<td[^>]*>(.*?)</td>', dotAll: true);
    final RegExp time = RegExp(r'^\d{2}:\d{2}$');
    final List<Map<String, Object>> out = <Map<String, Object>>[];
    DateTime? next;
    for (final RegExpMatch r in rows) {
      final List<String> c = cell
          .allMatches(r.group(ValueConstants.one)!)
          .map((RegExpMatch m) => _clean(m.group(ValueConstants.one)!))
          .toList();
      if (c.length != _cells) continue;
      final List<String> times = c.sublist(_firstTime, _cells);
      if (!times.every(time.hasMatch)) continue;
      final int? day = int.tryParse(
        RegExp(r'^\d{1,2}').stringMatch(c[ValueConstants.zero]) ?? '-',
      );
      final int? year = int.tryParse(
        RegExp(r'\b\d{4}\b').stringMatch(c[ValueConstants.zero]) ?? '-',
      );
      if (day == null || year == null) return const <Map<String, Object>>[];
      next ??= DateTime.utc(year);
      if (day != next.day || year != next.year) {
        return const <Map<String, Object>>[];
      }
      out.add(<String, Object>{
        'd': TimesRules.dayKey(next),
        'h': c[ValueConstants.one],
        't': times,
      });
      next = next.add(const Duration(days: ValueConstants.one));
    }
    return out;
  }

  static String tableJson(PlaceEntity place, List<Map<String, Object>> days) =>
      jsonEncode(<String, Object>{
        'source': 'namazvakitleri.diyanet.gov.tr',
        'placeId': place.diyanetId,
        'place': place.label,
        'days': days,
      });

  static String _clean(String s) => s
      .replaceAll(RegExp('<[^>]+>'), CharConstants.empty)
      .replaceAllMapped(
        RegExp(r'&#(\d+);'),
        (Match m) =>
            String.fromCharCode(int.parse(m.group(ValueConstants.one)!)),
      )
      .replaceAll('&amp;', '&')
      .replaceAll('&nbsp;', ' ')
      .trim();
}
