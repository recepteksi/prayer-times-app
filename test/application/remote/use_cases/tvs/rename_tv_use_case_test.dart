import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/application/remote/use_cases/tvs/rename_tv_use_case.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_keys_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

import '../remote_fakes.dart';

LinkedTvReadModel _tv(String id) => LinkedTvReadModel(
  tvId: id,
  tvKey: 'k-$id',
  phoneId: 'me',
  keys: const RemoteKeysReadModel(secret: 's', key: 'k'),
  code: 'ABC234',
  label: 'PENDİK',
);

void main() {
  late FakeStore store;

  setUp(
    () => store = FakeStore()..linked = <LinkedTvReadModel>[_tv('a'), _tv('b')],
  );

  test('names one TV on the phone; the other keeps its place', () {
    RenameTvUseCase(store)('b', '  Hall 2  ');
    expect(store.linked[0].title, 'PENDİK');
    expect(store.linked[1].name, 'Hall 2');
    expect(store.linked[1].title, 'Hall 2');
  });

  test('an empty name shows the place again', () {
    RenameTvUseCase(store)('a', 'Avlu');
    RenameTvUseCase(store)('a', '   ');
    expect(store.linked[0].name, isEmpty);
    expect(store.linked[0].title, 'PENDİK');
  });

  test('a long name is cut to the limit', () {
    RenameTvUseCase(store)('a', 'x' * (RemoteRules.maxName + 10));
    expect(store.linked[0].name.length, RemoteRules.maxName);
  });
}
