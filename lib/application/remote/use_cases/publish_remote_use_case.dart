import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_cipher_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_phone_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// Tells every paired phone what the TV shows now (its settings, its place as
/// a label, and the last change it applied from that phone), each sealed for
/// that phone alone, with where it listens on the local network (`lan`), and tells declined or removed phones they are gone (then
/// forgets them). Sends only when something changed, or once a day so the
/// site keeps it (`force`: now, after the owner answered a phone).
@lazySingleton
final class PublishRemoteUseCase {
  PublishRemoteUseCase(this._store, this._cipher, this._mailbox);

  static const Duration _refresh = Duration(days: 1);

  final RemoteStoreInterface _store;
  final RemoteCipherInterface _cipher;
  final RemoteMailboxInterface _mailbox;
  String? _last;
  DateTime _lastAt = DateTime.fromMillisecondsSinceEpoch(ValueConstants.zero);

  Future<void> call({
    required Map<String, Object?> settings,
    required String label,
    required DateTime now,
    String lan = CharConstants.empty,
    bool force = false,
  }) async {
    final RemoteTvReadModel? tv = _store.tv();
    if (tv == null || (tv.phones.isEmpty && tv.gone.isEmpty)) return;
    final String sameAs = jsonEncode(<Object?>[
      settings,
      label,
      lan,
      for (final RemotePhoneReadModel p in tv.phones) <Object?>[p.id, p.seq],
      for (final RemotePhoneReadModel p in tv.gone) p.id,
    ]);
    if (!force && sameAs == _last && now.isBefore(_lastAt.add(_refresh))) {
      return;
    }
    final Map<String, String> states = <String, String>{
      for (final RemotePhoneReadModel p in tv.phones)
        p.id: _cipher.sealFor(
          RemoteRules.state(
            applied: p.seq,
            settings: settings,
            label: label,
            lan: lan,
          ),
          mySecret: tv.keys.secret,
          theirKey: p.key,
        ),
      for (final RemotePhoneReadModel p in tv.gone)
        p.id: _cipher.sealFor(
          RemoteRules.gone,
          mySecret: tv.keys.secret,
          theirKey: p.key,
        ),
    };
    if (!await _mailbox.publish(tv.id, tv.token, states)) return;
    _last = sameAs;
    _lastAt = now;
    final RemoteTvReadModel latest = _store.tv() ?? tv;
    if (tv.gone.isNotEmpty) {
      _store.saveTv(
        latest.copyWith(
          gone: <RemotePhoneReadModel>[
            for (final RemotePhoneReadModel p in latest.gone)
              if (!tv.gone.contains(p)) p,
          ],
        ),
      );
    }
  }
}
