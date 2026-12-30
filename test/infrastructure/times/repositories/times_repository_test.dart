import 'dart:convert';
import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';
import 'package:prayer_times_tv/domain/times/enums/times_source_enum.dart';
import 'package:prayer_times_tv/domain/times/read_models/day_times_read_model.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/network/diyanet_client.dart';
import 'package:prayer_times_tv/infrastructure/place/services/zones_service.dart';
import 'package:prayer_times_tv/infrastructure/platform/file_store_interface.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_file_store.dart';
import 'package:prayer_times_tv/infrastructure/times/repositories/times_repository.dart';

/// A Diyanet that answers with [days], or is unreachable when null.
class _FakeDiyanet extends DiyanetClient {
  _FakeDiyanet([this.days]);

  final List<Map<String, Object>>? days;

  @override
  Future<List<Map<String, Object>>> fetchYearlyTable(PlaceEntity place) async =>
      days ?? (throw const SocketException('offline'));
}

class _FullStorage implements FileStoreInterface {
  @override
  Iterable<String> names() => const <String>[];

  @override
  String? read(String name) => null;

  @override
  void write(String name, String text) =>
      throw const FileSystemException('No space left on device');

  @override
  void delete(String name) {}

  @override
  DateTime modified(String name) => DateTime(2026);
}

List<Map<String, Object>> _pendikPage() => DiyanetClient.parseYearlyTable(
  File('test/diyanet_sample.html').readAsStringSync(),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parses Diyanet yearly table exactly like the bundled data', () {
    final List<Map<String, Object>> days = _pendikPage();
    final Object? bundled = (jsonDecode(
      File('assets/data/times_9545.json').readAsStringSync(),
    ) as Map<String, Object?>)['days'];
    expect(days.length, 365);
    expect(jsonEncode(days), jsonEncode(bundled));
  });

  // Diyanet's yearly table is already next year's in late December: a place
  // chosen then had no official times until New Year, and the board kept asking
  // for Wi-Fi (2026-12-23).
  test('a place chosen in late December has official times today', () async {
    String row(DateTime d, String month) =>
        '<tr><td>${d.day.toString().padLeft(2, '0')} $month ${d.year} Cuma</td>'
        '<td>14 Recep 1448</td><td>06:46</td><td>08:18</td><td>13:07</td>'
        '<td>15:25</td><td>17:46</td><td>19:13</td></tr>';
    final String page = <String>[
      '<caption id="table-caption-monthly"></caption>',
      for (int d = 23; d <= 31; d++) row(DateTime(2026, 12, d), 'Aralık'),
      for (int d = 1; d <= 22; d++) row(DateTime(2027, 1, d), 'Ocak'),
      '</table><caption id="table-caption-yearly"></caption>',
      for (int i = 0; i < 365; i++) row(DateTime.utc(2027, 1, 1 + i), 'Ay'),
      '</table>',
    ].join();
    final List<Map<String, Object>> days = DiyanetClient.parseDays(page);
    expect(days.length, 9 + 365);

    final Directory dir = Directory.systemTemp.createTempSync('december');
    addTearDown(() => dir.deleteSync(recursive: true));
    final AppStorage storage = AppStorage(files: PlatformFileStore(dir.path));
    const PlaceEntity place = PlaceEntity(
      diyanetId: 17865,
      district: 'AVCILAR',
      province: 'İSTANBUL',
    );
    final DateTime today = DateTime.utc(2026, 12, 23);
    await TimesRepository(
      storage,
      _FakeDiyanet(days),
      ZonesService(),
    ).switchTo(place);
    expect(File('${dir.path}/diyanet_17865_2027.json').existsSync(), isTrue);

    final TimesRepository later = TimesRepository(
      storage,
      _FakeDiyanet(),
      ZonesService(),
    );
    await later.load(place);
    expect(later.forDate(today).source, TimesSourceEnum.diyanet);
    expect(later.officialDaysLeft(today, max: 8), 8);
    expect(later.needsDownload(today), isFalse);
  });

  test('a page of any other time of the year gives its year only', () {
    final String html = File('test/diyanet_sample.html').readAsStringSync();
    expect(
      jsonEncode(DiyanetClient.parseDays(html)),
      jsonEncode(DiyanetClient.parseYearlyTable(html)),
    );
  });

  test('official day and next-year estimate', () async {
    final TimesRepository repo = TimesRepository(
      const AppStorage(),
      _FakeDiyanet(),
      ZonesService(),
    );
    await repo.load(PlaceRules.home);
    final DayTimesReadModel d = repo.forDate(DateTime.utc(2026, 11, 20));
    expect(d.source, TimesSourceEnum.diyanet);
    expect(d.minutes, <int>[380, 469, 774, 925, 1069, 1152]);
    expect(d.hijri, endsWith(' 1448'));
    for (
      DateTime day = DateTime.utc(2027);
      day.year == 2027;
      day = day.add(const Duration(days: 1))
    ) {
      final DayTimesReadModel e = repo.forDate(day);
      final DayTimesReadModel ref = repo.forDate(
        DateTime.utc(2026, day.month, day.day),
      );
      expect(e.source, TimesSourceEnum.estimated);
      for (int i = 0; i < 6; i++) {
        expect(
          (e.minutes[i] - ref.minutes[i]).abs(),
          lessThanOrEqualTo(2),
          reason: '$day #$i',
        );
      }
    }
  });

  test('offline calculation works for any year, and data-left count', () async {
    final TimesRepository repo = TimesRepository(
      const AppStorage(),
      _FakeDiyanet(),
      ZonesService(),
    );
    await repo.load(PlaceRules.home);
    for (final DateTime day in <DateTime>[
      DateTime.utc(2036, 2, 29),
      DateTime.utc(2036, 6, 21),
      DateTime.utc(2036, 12, 21),
    ]) {
      final DayTimesReadModel e = repo.forDate(day);
      expect(e.source, TimesSourceEnum.estimated);
      for (int i = 1; i < 6; i++) {
        expect(e.minutes[i], greaterThan(e.minutes[i - 1]), reason: '$day');
      }
      final DayTimesReadModel ref = repo.forDate(
        DateTime.utc(2026, day.month, day.month == 2 ? 28 : day.day),
      );
      for (int i = 0; i < 6; i++) {
        expect(
          (e.minutes[i] - ref.minutes[i]).abs(),
          lessThanOrEqualTo(3),
          reason: '$day #$i',
        );
      }
    }
    expect(repo.officialDaysLeft(DateTime.utc(2026, 12, 25), max: 8), 7);
    expect(repo.officialDaysLeft(DateTime.utc(2026, 11, 20), max: 8), 8);
    expect(repo.officialDaysLeft(DateTime.utc(2027, 1, 2), max: 8), 0);
  });

  test('a place without a table has no official data', () async {
    final TimesRepository other = TimesRepository(
      const AppStorage(),
      _FakeDiyanet(),
      ZonesService(),
    );
    await other.load(
      const PlaceEntity(
        diyanetId: 9541,
        district: 'İSTANBUL',
        province: 'İSTANBUL',
      ),
    );
    expect(other.lastOfficialDate, isNull);
  });

  test("changing place: only with that place's official table", () async {
    final Directory dir = Directory.systemTemp.createTempSync('times');
    addTearDown(() => dir.deleteSync(recursive: true));
    final AppStorage storage = AppStorage(
      files: PlatformFileStore.open(dir.path),
    );
    const PlaceEntity kartal = PlaceEntity(
      diyanetId: 9538,
      district: 'KARTAL',
      province: 'İSTANBUL',
    );
    final List<Map<String, Object>> kartalDays = <Map<String, Object>>[
      for (final Map<String, Object> d in _pendikPage())
        <String, Object>{
          ...d,
          't': <String>[
            for (final String t in d['t']! as List<String>)
              t.replaceRange(4, 5, '${(int.parse(t[4]) + 1) % 10}'),
          ],
        },
    ];

    final TimesRepository repo = TimesRepository(
      storage,
      _FakeDiyanet(),
      ZonesService(),
    );
    await repo.load(PlaceRules.home);
    final Either<Failure, int> refused = await repo.switchTo(kartal);
    expect(refused.isLeft, isTrue);
    expect(repo.place, PlaceRules.home);
    expect(repo.forDate(DateTime.utc(2026, 11, 20)).minutes.first, 380);

    final TimesRepository online = TimesRepository(
      storage,
      _FakeDiyanet(kartalDays),
      ZonesService(),
    );
    await online.load(PlaceRules.home);
    expect((await online.switchTo(kartal)).right, 365);
    expect(online.place, kartal);
    expect(online.forDate(DateTime.utc(2026, 11, 20)).minutes.first, 381);

    final TimesRepository later = TimesRepository(
      storage,
      _FakeDiyanet(),
      ZonesService(),
    );
    await later.load(kartal);
    expect(
      later.forDate(DateTime.utc(2026, 11, 20)).source,
      TimesSourceEnum.diyanet,
    );
    expect((await later.switchTo(PlaceRules.home)).right, 0);
    expect(later.forDate(DateTime.utc(2026, 11, 20)).minutes.first, 380);
    expect((await later.switchTo(kartal)).right, 0);
    expect(later.forDate(DateTime.utc(2026, 11, 20)).minutes.first, 381);
  });

  // 2026-12-23: the write threw through the place picker, so a TV with a full
  // storage could not change its place although the table had arrived.
  test('a full storage does not stop a new place or a new year', () async {
    final TimesRepository repo = TimesRepository(
      AppStorage(files: _FullStorage()),
      _FakeDiyanet(_pendikPage()),
      ZonesService(),
    );
    const PlaceEntity kartal = PlaceEntity(
      diyanetId: 9538,
      district: 'KARTAL',
      province: 'İSTANBUL',
    );
    await repo.load(PlaceRules.home);
    expect((await repo.switchTo(kartal)).right, 365);
    expect(repo.place, kartal);
    expect(
      repo.forDate(DateTime.utc(2026, 11, 20)).source,
      TimesSourceEnum.diyanet,
    );
    expect((await repo.download()).right, 365);
  });

  test('clean-up keeps the storage small', () {
    final Directory dir = Directory.systemTemp.createTempSync('clean');
    addTearDown(() => dir.deleteSync(recursive: true));
    void put(String name, int ageDays) => File('${dir.path}/$name')
      ..writeAsStringSync('{}')
      ..setLastModifiedSync(DateTime.now().subtract(Duration(days: ageDays)));
    put('diyanet_9545_2024.json', 700);
    put('diyanet_9545_2025.json', 300);
    put('diyanet_9545_2026.json', 10);
    put('diyanet_1_2026.json', 5);
    put('diyanet_2_2026.json', 6);
    put('diyanet_3_2026.json', 7);
    put('diyanet_4_2025.json', 1);
    put('settings.json.tmp', 0);
    put('settings.json', 0);
    final TimesRepository repo = TimesRepository(
      AppStorage(files: PlatformFileStore.open(dir.path)),
      _FakeDiyanet(),
      ZonesService(),
    );
    expect(repo.cleanUp(DateTime.utc(2026, 11, 27)), 4);
    expect(
      dir
          .listSync()
          .map((FileSystemEntity f) => f.uri.pathSegments.last)
          .toSet(),
      <String>{
        'diyanet_9545_2025.json',
        'diyanet_9545_2026.json',
        'diyanet_1_2026.json',
        'diyanet_2_2026.json',
        'settings.json',
      },
    );
  });
}
