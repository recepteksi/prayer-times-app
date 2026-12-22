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
/// on the page's language, and rejects a table with a gap or reordering. In
/// late December the yearly table is already the next year's; [parseDays] puts
/// the days before it, from the page's 30-day table, in front.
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
  static const String _monthly = 'id="table-caption-monthly"';
  static const String _yearly = 'id="table-caption-yearly"';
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
    final List<Map<String, Object>> days = parseDays(
      await _get('/tr-TR/${place.diyanetId}', _pageTimeout),
    );
    if (days.length < _minDays) {
      throw const FormatException('Yearly table not found');
    }
    return days;
  }

  static List<Map<String, Object>> parseDays(String html) {
    final List<Map<String, Object>> year = parseYearlyTable(html);
    if (year.isEmpty) return year;
    final DateTime first = DateTime.parse('${year.first['d']}T00:00:00Z');
    final List<List<String>> before = _rows(html, _monthly)
        .where((List<String> c) => (_yearOf(c) ?? first.year) < first.year)
        .toList();
    return <Map<String, Object>>[
      ..._dated(before, first.subtract(Duration(days: before.length))),
      ...year,
    ];
  }

  static List<Map<String, Object>> parseYearlyTable(String html) {
    final List<List<String>> rows = _rows(html, _yearly);
    final int? year = rows.isEmpty ? null : _yearOf(rows.first);
    return year == null
        ? const <Map<String, Object>>[]
        : _dated(rows, DateTime.utc(year));
  }

  static List<Map<String, Object>> _dated(
    List<List<String>> rows,
    DateTime first,
  ) {
    final List<Map<String, Object>> out = <Map<String, Object>>[];
    DateTime next = first;
    for (final List<String> c in rows) {
      if (_dayOf(c) != next.day || _yearOf(c) != next.year) {
        return const <Map<String, Object>>[];
      }
      out.add(<String, Object>{
        'd': TimesRules.dayKey(next),
        'h': c[ValueConstants.one],
        't': c.sublist(_firstTime),
      });
      next = next.add(const Duration(days: ValueConstants.one));
    }
    return out;
  }

  static int? _dayOf(List<String> cells) => int.tryParse(
    RegExp(r'^\d{1,2}').stringMatch(cells[ValueConstants.zero]) ?? '-',
  );

  static int? _yearOf(List<String> cells) => int.tryParse(
    RegExp(r'\b\d{4}\b').stringMatch(cells[ValueConstants.zero]) ?? '-',
  );

  static List<List<String>> _rows(String html, String caption) {
    final int start = html.indexOf(caption);
    if (start < ValueConstants.zero) return const <List<String>>[];
    final int end = html.indexOf('</table>', start);
    final Iterable<RegExpMatch> rows =
        RegExp(r'<tr[^>]*>(.*?)</tr>', dotAll: true).allMatches(
          html.substring(start, end < ValueConstants.zero ? html.length : end),
        );
    final RegExp cell = RegExp(r'<td[^>]*>(.*?)</td>', dotAll: true);
    final RegExp time = RegExp(r'^\d{2}:\d{2}$');
    return <List<String>>[
      for (final RegExpMatch r in rows)
        if (cell
                .allMatches(r.group(ValueConstants.one)!)
                .map((RegExpMatch m) => _clean(m.group(ValueConstants.one)!))
                .toList()
            case final List<String> c
            when c.length == _cells && c.skip(_firstTime).every(time.hasMatch))
          c,
    ];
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
