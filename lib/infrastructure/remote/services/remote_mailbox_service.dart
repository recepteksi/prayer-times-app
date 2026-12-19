import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_service.dart';
import 'package:prayer_times_tv/domain/remote/enums/remote_message_enum.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_link_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_http.dart';

/// The site's mailbox (site/api/remote.js): every call is a POST of JSON with
/// an `action`, so no id or token sits in an address. A message travels as
/// `{p: phone id, k: join|set, b: sealed body}`. [site] is the site's address
/// (`SITE_URL`); any failure is false or null, and the next check tries again.
@LazySingleton(as: RemoteMailboxInterface)
class RemoteMailboxService extends BaseService
    implements RemoteMailboxInterface {
  static const String site = String.fromEnvironment(
    'SITE_URL',
    defaultValue: 'https://prayer-times-tv.vercel.app',
  );
  static const String _api = '$site/api/remote';
  static const String _agent = 'PrayerTimesTV';
  static const Duration _timeout = Duration(seconds: 20);

  @override
  String pairLink(RemoteLinkReadModel link) => RemoteRules.link(site, link);

  @override
  Future<bool> register(String tvId, String token) =>
      _ok(<String, Object?>{'action': 'register', 'tv': tvId, 'token': token});

  @override
  Future<bool> send(String tvId, RemoteEnvelopeReadModel message) =>
      _ok(<String, Object?>{
        'action': 'send',
        'tv': tvId,
        'msg': <String, Object?>{
          'p': message.phone,
          'k': message.kind.name,
          'b': message.body,
        },
      });

  @override
  Future<List<RemoteEnvelopeReadModel>?> take(String tvId, String token) =>
      guardOr(() async {
        final Object? list = (await _post(<String, Object?>{
          'action': 'take',
          'tv': tvId,
          'token': token,
        }))['messages'];
        return <RemoteEnvelopeReadModel>[
          for (final Object? m in list! as List<Object?>) ?_envelope(m),
        ];
      }, null);

  @override
  Future<bool> publish(String tvId, String token, Map<String, String> states) =>
      _ok(<String, Object?>{
        'action': 'publish',
        'tv': tvId,
        'token': token,
        'states': states,
      });

  @override
  Future<String?> state(String tvId, String phoneId) => guardOr(
    () async =>
        (await _post(<String, Object?>{
              'action': 'state',
              'tv': tvId,
              'phone': phoneId,
            }))['state']
            as String?,
    null,
  );

  static RemoteEnvelopeReadModel? _envelope(Object? m) => switch (m) {
    {'p': final String p, 'k': final String k, 'b': final String b} =>
      switch (RemoteMessageEnum.values.where((e) => e.name == k).firstOrNull) {
        final RemoteMessageEnum kind => RemoteEnvelopeReadModel(
          phone: p,
          kind: kind,
          body: b,
        ),
        null => null,
      },
    _ => null,
  };

  Future<bool> _ok(Map<String, Object?> body) => guardOr(() async {
    await _post(body);
    return true;
  }, false);

  static Future<Map<String, Object?>> _post(Map<String, Object?> body) async =>
      (jsonDecode(
        await PlatformHttp.postJson(
          _api,
          jsonEncode(body),
          userAgent: _agent,
          timeout: _timeout,
        ),
      ) as Map<Object?, Object?>).cast<String, Object?>();
}
