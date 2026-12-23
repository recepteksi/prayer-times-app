import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_keys_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_phone_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_file_store.dart';
import 'package:prayer_times_tv/infrastructure/remote/repositories/remote_store_repository.dart';

/// A fresh store over [dir], as after a power cycle.
RemoteStoreRepository _store(Directory dir) =>
    RemoteStoreRepository(AppStorage(files: PlatformFileStore.open(dir.path)));

final DateTime _at = DateTime.utc(2026, 12, 19, 13);

RemotePhoneReadModel _phone(String id, {int seq = 0}) => RemotePhoneReadModel(
  id: id,
  key: 'key-$id',
  code: 'ABC234',
  since: _at,
  seq: seq,
);

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('remote'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('a TV keeps its keys, pairing and phones across restarts', () {
    expect(_store(dir).tv(), isNull);
    final RemoteTvReadModel tv = RemoteTvReadModel(
      id: 'tv',
      token: 'token',
      keys: const RemoteKeysReadModel(secret: 's', key: 'k'),
      pairKey: 'pair',
      pairUntil: _at,
      phones: <RemotePhoneReadModel>[_phone('a', seq: 4)],
      waiting: <RemotePhoneReadModel>[_phone('b')],
      gone: <RemotePhoneReadModel>[_phone('c', seq: 1)],
    );
    _store(dir).saveTv(tv);
    expect(_store(dir).tv(), tv);
  });

  test('a phone keeps its TVs, their keys and last report', () {
    expect(_store(dir).tvs(), isEmpty);
    final List<LinkedTvReadModel> tvs = <LinkedTvReadModel>[
      LinkedTvReadModel(
        tvId: 'one',
        tvKey: 'tvk',
        phoneId: 'me',
        keys: const RemoteKeysReadModel(secret: 's', key: 'k'),
        code: 'XYZ789',
        status: LinkedTvStatusEnum.linked,
        seq: 3,
        applied: 2,
        settings: const <String, Object?>{
          'colors': 'navyGold',
          'place': <String, Object?>{'id': 1, 'district': 'A', 'province': 'B'},
        },
        pending: const <String, Object?>{'font': 'serif'},
        label: 'PENDİK',
        lan: '192.168.1.20:47800',
        name: 'Cami alt kat',
        checkedAt: _at,
        seenAt: _at.subtract(const Duration(minutes: 1)),
        askedAt: _at,
      ),
      const LinkedTvReadModel(
        tvId: 'two',
        tvKey: 'tvk2',
        phoneId: 'me2',
        keys: RemoteKeysReadModel(secret: 's2', key: 'k2'),
        code: 'QQQ222',
      ),
    ];
    _store(dir).saveTvs(tvs);
    expect(_store(dir).tvs(), tvs);
  });

  test('a TV list saved before 1.19 (no address, no name) still reads', () {
    _store(dir).saveTvs(const <LinkedTvReadModel>[
      LinkedTvReadModel(
        tvId: 'one',
        tvKey: 'tvk',
        phoneId: 'me',
        keys: RemoteKeysReadModel(secret: 's', key: 'k'),
        code: 'XYZ789',
        lan: '192.168.1.20:47800',
      ),
    ]);
    for (final File f in dir.listSync(recursive: true).whereType<File>()) {
      final String text = f.readAsStringSync();
      if (!text.contains('"lan"')) continue;
      final List<Object?> list = jsonDecode(text) as List<Object?>;
      for (final Object? t in list) {
        (t! as Map<String, Object?>)
          ..remove('lan')
          ..remove('name');
      }
      f.writeAsStringSync(jsonEncode(list));
    }
    final LinkedTvReadModel old = _store(dir).tvs().single;
    expect(old.lan, isEmpty, reason: 'the site carries it until the TV tells');
    expect(old.name, isEmpty, reason: 'no name: the place is shown');
    expect(old.tvId, 'one');
  });

  test('the keys stay out of settings.json', () {
    _store(dir).saveTvs(<LinkedTvReadModel>[
      const LinkedTvReadModel(
        tvId: 'one',
        tvKey: 'tvk',
        phoneId: 'me',
        keys: RemoteKeysReadModel(secret: 'very-secret', key: 'k'),
        code: 'XYZ789',
      ),
    ]);
    expect(File('${dir.path}/settings.json').existsSync(), isFalse);
    expect(
      File('${dir.path}/tvs.json').readAsStringSync(),
      contains('very-secret'),
    );
  });

  test('a broken file or entry reads as nothing, never a crash', () {
    File('${dir.path}/remote.json').writeAsStringSync('{"id": 5');
    File('${dir.path}/tvs.json').writeAsStringSync(
      '[{"tv":"x"}, 7, {"tv":"a","tvKey":"b","phone":"c","secret":"d",'
      '"key":"e","code":"f","status":"strange","settings":"no"}]',
    );
    expect(_store(dir).tv(), isNull);
    final List<LinkedTvReadModel> tvs = _store(dir).tvs();
    expect(tvs.length, 1);
    expect(tvs.single.status, LinkedTvStatusEnum.waiting);
    expect(tvs.single.settings, isEmpty);
    File('${dir.path}/tvs.json').writeAsStringSync('{}');
    expect(_store(dir).tvs(), isEmpty);
  });
}
