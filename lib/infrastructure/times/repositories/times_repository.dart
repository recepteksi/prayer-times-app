import 'dart:convert';

import 'package:either_dart/either.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_repository.dart';
import 'package:prayer_times_tv/core/constants/failure_message_key.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/interfaces/zones_interface.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';
import 'package:prayer_times_tv/domain/times/enums/times_source_enum.dart';
import 'package:prayer_times_tv/domain/times/interfaces/times_repository_interface.dart';
import 'package:prayer_times_tv/domain/times/read_models/day_times_read_model.dart';
import 'package:prayer_times_tv/domain/times/rules/place_times_rules.dart';
import 'package:prayer_times_tv/domain/times/rules/times_rules.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/network/diyanet_client.dart';
import 'package:prayer_times_tv/infrastructure/platform/file_store_interface.dart';

/// Diyanet's yearly tables for the chosen place: Pendik's is bundled in the
/// APK, others are downloaded and kept as `diyanet_<id>_<year>.json` (the year
/// of the last day: one fetched in late December begins with the old year's
/// last days).
///
/// The board asks for the same one or two days every minute, so [forDate]
/// keeps the last few ([_cacheSize]). A corrupt stored file is skipped,
/// unreadable storage leaves the bundled data working, and a table that a full
/// storage refuses is used until the app closes. [cleanUp] keeps the
/// TV's small storage small: this place's years before last year go (the
/// newest table always stays, it is the reference for estimates); other
/// places lose past years and all but the [TimesRules.keepOtherPlaces] most
/// recently downloaded; leftover `.tmp` files from an interrupted write go.
@LazySingleton(as: TimesRepositoryInterface)
class TimesRepository extends BaseRepository
    implements TimesRepositoryInterface {
  TimesRepository(AppStorage storage, this._client, this._zones)
    : _files = storage.files;

  static const int _cacheSize = 8;
  static const int _minutesPerHour = 60;
  static const int _yearLength = 4;

  final DiyanetClient _client;
  final ZonesInterface _zones;
  final FileStoreInterface? _files;
  final Map<String, List<int>> _minutes = <String, List<int>>{};
  final Map<String, String> _hijri = <String, String>{};
  final Set<int> _years = <int>{};
  final Map<String, DayTimesReadModel> _cache = <String, DayTimesReadModel>{};
  PlaceEntity _place = PlaceRules.home;
  late PlaceTimesRules _rules = PlaceTimesRules(_place, _zones.offset);

  @override
  PlaceEntity get place => _place;

  @override
  DateTime? get lastOfficialDate {
    if (_minutes.isEmpty) return null;
    final List<String> keys = _minutes.keys.toList()..sort();
    return DateTime.parse('${keys.last}T00:00:00Z');
  }

  @override
  Future<void> load(PlaceEntity place) async {
    _place = place;
    _rules = PlaceTimesRules(place, _zones.offset);
    _minutes.clear();
    _hijri.clear();
    _years.clear();
    _cache.clear();
    if (TimesRules.bundledPlaceIds.contains(place.diyanetId)) {
      _ingest(
        await rootBundle.loadString(
          'assets/data/times_${place.diyanetId}.json',
        ),
      );
    }
    final FileStoreInterface? files = _files;
    if (files == null) return;
    for (final String name in guardSyncOr(
      () => files.names().toList(),
      const <String>[],
    )) {
      if (name.startsWith('diyanet_${place.diyanetId}_') &&
          name.endsWith('.json')) {
        guardSyncOr<void>(() => _ingest(files.read(name)!), null);
      }
    }
  }

  void _ingest(String json) {
    final Map<String, Object?> data =
        (jsonDecode(json) as Map<Object?, Object?>).cast<String, Object?>();
    for (final Object? d in data['days']! as List<Object?>) {
      final Map<Object?, Object?> day = d! as Map<Object?, Object?>;
      final String key = day['d']! as String;
      _minutes[key] = _rules.table(DateTime.parse('${key}T00:00:00Z'), <int>[
        for (final Object? t in day['t']! as List<Object?>)
          _toMinutes(t! as String),
      ]);
      _hijri[key] = day['h']! as String;
      _years.add(int.parse(key.substring(ValueConstants.zero, _yearLength)));
    }
    _cache.clear();
  }

  static int _toMinutes(String hhmm) {
    final List<String> p = hhmm.split(':');
    return int.parse(p[ValueConstants.zero]) * _minutesPerHour +
        int.parse(p[ValueConstants.one]);
  }

  @override
  bool needsDownload(DateTime today) => !_minutes.containsKey(
    TimesRules.dayKey(
      today.add(const Duration(days: TimesRules.refreshAheadDays)),
    ),
  );

  @override
  int officialDaysLeft(DateTime today, {required int max}) {
    final DateTime d = DateTime.utc(today.year, today.month, today.day);
    int n = ValueConstants.zero;
    while (n < max &&
        _minutes.containsKey(TimesRules.dayKey(d.add(Duration(days: n))))) {
      n++;
    }
    return n;
  }

  @override
  DayTimesReadModel forDate(DateTime date) {
    final DateTime d = DateTime.utc(date.year, date.month, date.day);
    final String key = TimesRules.dayKey(d);
    final DayTimesReadModel? hit = _cache[key];
    if (hit != null) return hit;
    if (_cache.length > _cacheSize) _cache.clear();
    final List<int>? official = _minutes[key];
    return _cache[key] = official != null
        ? DayTimesReadModel(
            date: d,
            minutes: official,
            source: TimesSourceEnum.diyanet,
            hijri: _hijri[key],
          )
        : DayTimesReadModel(
            date: d,
            minutes: _rules.estimate(
              d,
              _years,
              (DateTime day) => _minutes[TimesRules.dayKey(day)],
            ),
            source: TimesSourceEnum.estimated,
          );
  }

  @override
  Future<Either<Failure, int>> download() => guard(() async {
    final List<Map<String, Object>> days = await _client.fetchYearlyTable(
      _place,
    );
    _ingest(_store(_place, days));
    return days.length;
  }, const NetworkFailure(FailureMessageKey.network));

  @override
  Future<Either<Failure, int>> switchTo(PlaceEntity next) async {
    final Either<Failure, List<Map<String, Object>>> fetched = await guard(
      () => _client.fetchYearlyTable(next),
      const NetworkFailure(FailureMessageKey.placeNeedsInternet),
    );
    if (fetched.isLeft) {
      if (!_hasLocalTable(next)) return Left<Failure, int>(fetched.left);
      await load(next);
      return const Right<Failure, int>(ValueConstants.zero);
    }
    final List<Map<String, Object>> days = fetched.right;
    final String json = _store(next, days);
    await load(next);
    _ingest(json);
    return Right<Failure, int>(days.length);
  }

  @override
  int cleanUp(DateTime today) {
    final FileStoreInterface? files = _files;
    if (files == null) return ValueConstants.zero;
    int deleted = ValueConstants.zero;
    void delete(String name) {
      final bool done = guardSyncOr(() {
        files.delete(name);
        return true;
      }, false);
      if (done) deleted++;
    }

    guardSyncOr<void>(() => _sweep(files, today, delete), null);
    return deleted;
  }

  void _sweep(
    FileStoreInterface files,
    DateTime today,
    void Function(String name) delete,
  ) {
    final RegExp table = RegExp(r'^diyanet_(\d+)_(\d{4})\.json$');
    final List<(int, String)> mine = <(int, String)>[];
    final Map<int, List<(int, String)>> others = <int, List<(int, String)>>{};
    for (final String name in files.names().toList()) {
      if (name.endsWith('.tmp')) {
        delete(name);
        continue;
      }
      final RegExpMatch? m = table.firstMatch(name);
      if (m == null) continue;
      final int id = int.parse(m.group(ValueConstants.one)!);
      final int year = int.parse(m.group(ValueConstants.two)!);
      (id == _place.diyanetId
              ? mine
              : others.putIfAbsent(id, () => <(int, String)>[]))
          .add((year, name));
    }
    if (mine.isNotEmpty) {
      final int newest = mine
          .map(((int, String) e) => e.$1)
          .reduce((int a, int b) => a > b ? a : b);
      for (final (int year, String name) in mine) {
        if (year < today.year - ValueConstants.one && year != newest) {
          delete(name);
        }
      }
    }
    for (final List<(int, String)> place in others.values) {
      for (final (int, String) old
          in place.where(((int, String) e) => e.$1 < today.year).toList()) {
        delete(old.$2);
        place.remove(old);
      }
    }
    final List<List<(int, String)>> ranked =
        others.values
            .where((List<(int, String)> place) => place.isNotEmpty)
            .toList()
          ..sort(
            (List<(int, String)> a, List<(int, String)> b) =>
                _newestChange(files, b).compareTo(_newestChange(files, a)),
          );
    for (final List<(int, String)> place in ranked.skip(
      TimesRules.keepOtherPlaces,
    )) {
      for (final (int, String) file in place) {
        delete(file.$2);
      }
    }
  }

  DateTime _newestChange(FileStoreInterface store, List<(int, String)> files) =>
      files
          .map(
            ((int, String) e) => guardSyncOr(
              () => store.modified(e.$2),
              DateTime.fromMillisecondsSinceEpoch(ValueConstants.zero),
            ),
          )
          .reduce((DateTime a, DateTime b) => a.isAfter(b) ? a : b);

  bool _hasLocalTable(PlaceEntity p) =>
      TimesRules.bundledPlaceIds.contains(p.diyanetId) ||
      guardSyncOr(
        () =>
            _files?.names().any(
              (String name) =>
                  name.startsWith('diyanet_${p.diyanetId}_') &&
                  name.endsWith('.json'),
            ) ??
            false,
        false,
      );

  String _store(PlaceEntity p, List<Map<String, Object>> days) {
    final String json = DiyanetClient.tableJson(p, days);
    final String year = days.last['d']!.toString().substring(
      ValueConstants.zero,
      _yearLength,
    );
    guardSyncOr<void>(
      () => _files?.write('diyanet_${p.diyanetId}_$year.json', json),
      null,
    );
    return json;
  }
}
