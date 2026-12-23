import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_repository.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_keys_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_phone_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_lan_rules.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/platform/file_store_interface.dart';

/// `remote.json` (a TV's own side of the link) and `tvs.json` (the TVs a
/// phone manages) in the app's private storage, apart from `settings.json` so
/// the keys never travel with the settings. A file that cannot be read, or an
/// entry in another shape, reads as nothing.
@LazySingleton(as: RemoteStoreInterface)
class RemoteStoreRepository extends BaseRepository
    implements RemoteStoreInterface {
  RemoteStoreRepository(AppStorage storage) : _store = storage.files;

  static const String _tvFile = 'remote.json';
  static const String _tvsFile = 'tvs.json';

  final FileStoreInterface? _store;

  @override
  RemoteTvReadModel? tv() =>
      guardSyncOr(() => _tv(jsonDecode(_store?.read(_tvFile) ?? 'null')), null);

  @override
  void saveTv(RemoteTvReadModel tv) => guardSyncOr<void>(
    () => _store?.write(
      _tvFile,
      jsonEncode(<String, Object?>{
        'id': tv.id,
        'token': tv.token,
        'secret': tv.keys.secret,
        'key': tv.keys.key,
        'pairKey': tv.pairKey,
        'pairUntil': tv.pairUntil?.toIso8601String(),
        'phones': tv.phones.map(_phoneJson).toList(),
        'waiting': tv.waiting.map(_phoneJson).toList(),
        'gone': tv.gone.map(_phoneJson).toList(),
      }),
    ),
    null,
  );

  @override
  List<LinkedTvReadModel> tvs() => guardSyncOr(
    () => <LinkedTvReadModel>[
      for (final Object? t
          in jsonDecode(_store?.read(_tvsFile) ?? '[]') as List<Object?>)
        ?_linked(t),
    ],
    <LinkedTvReadModel>[],
  );

  @override
  void saveTvs(List<LinkedTvReadModel> tvs) => guardSyncOr<void>(
    () => _store?.write(
      _tvsFile,
      jsonEncode(<Object?>[
        for (final LinkedTvReadModel t in tvs)
          <String, Object?>{
            'tv': t.tvId,
            'tvKey': t.tvKey,
            'phone': t.phoneId,
            'secret': t.keys.secret,
            'key': t.keys.key,
            'code': t.code,
            'status': t.status.name,
            'seq': t.seq,
            'applied': t.applied,
            'settings': t.settings,
            'pending': t.pending,
            'label': t.label,
            'lan': t.lan,
            'name': t.name,
            'checkedAt': t.checkedAt?.toIso8601String(),
            'seenAt': t.seenAt?.toIso8601String(),
            'askedAt': t.askedAt?.toIso8601String(),
          },
      ]),
    ),
    null,
  );

  static RemoteTvReadModel? _tv(Object? json) => switch (json) {
    {
      'id': final String id,
      'token': final String token,
      'secret': final String secret,
      'key': final String key,
    } =>
      RemoteTvReadModel(
        id: id,
        token: token,
        keys: RemoteKeysReadModel(secret: secret, key: key),
        pairKey: json['pairKey'] as String? ?? CharConstants.empty,
        pairUntil: _date(json['pairUntil']),
        phones: _phones(json['phones']),
        waiting: _phones(json['waiting']),
        gone: _phones(json['gone']),
      ),
    _ => null,
  };

  static List<RemotePhoneReadModel> _phones(Object? json) =>
      <RemotePhoneReadModel>[
        if (json is List<Object?>)
          for (final Object? p in json) ?_phone(p),
      ];

  static RemotePhoneReadModel? _phone(Object? json) => switch (json) {
    {
      'id': final String id,
      'key': final String key,
      'code': final String code,
      'since': final String since,
      'seq': final int seq,
    } =>
      switch (DateTime.tryParse(since)) {
        final DateTime at => RemotePhoneReadModel(
          id: id,
          key: key,
          code: code,
          since: at,
          seq: seq,
        ),
        null => null,
      },
    _ => null,
  };

  static Map<String, Object?> _phoneJson(RemotePhoneReadModel p) =>
      <String, Object?>{
        'id': p.id,
        'key': p.key,
        'code': p.code,
        'since': p.since.toIso8601String(),
        'seq': p.seq,
      };

  static LinkedTvReadModel? _linked(Object? json) => switch (json) {
    {
      'tv': final String tv,
      'tvKey': final String tvKey,
      'phone': final String phone,
      'secret': final String secret,
      'key': final String key,
      'code': final String code,
    } =>
      LinkedTvReadModel(
        tvId: tv,
        tvKey: tvKey,
        phoneId: phone,
        keys: RemoteKeysReadModel(secret: secret, key: key),
        code: code,
        status:
            LinkedTvStatusEnum.values
                .where((LinkedTvStatusEnum s) => s.name == json['status'])
                .firstOrNull ??
            LinkedTvStatusEnum.waiting,
        seq: json['seq'] as int? ?? ValueConstants.zero,
        applied: json['applied'] as int? ?? ValueConstants.zero,
        settings: switch (json['settings']) {
          final Map<String, Object?> m => m,
          _ => const <String, Object?>{},
        },
        pending: switch (json['pending']) {
          final Map<String, Object?> m => m,
          _ => const <String, Object?>{},
        },
        label: json['label'] as String? ?? CharConstants.empty,
        lan: switch (json['lan']) {
          final String lan when RemoteLanRules.isAddress(lan) => lan,
          _ => CharConstants.empty,
        },
        name: json['name'] as String? ?? CharConstants.empty,
        checkedAt: _date(json['checkedAt']),
        seenAt: _date(json['seenAt']),
        askedAt: _date(json['askedAt']),
      ),
    _ => null,
  };

  static DateTime? _date(Object? v) =>
      v is String ? DateTime.tryParse(v) : null;
}
