import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_service.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/times/enums/fajr_rule_enum.dart';
import 'package:prayer_times_tv/domain/update/enums/app_store_enum.dart';
import 'package:prayer_times_tv/domain/update/enums/update_result_enum.dart';
import 'package:prayer_times_tv/domain/update/interfaces/update_interface.dart';
import 'package:prayer_times_tv/domain/update/read_models/update_check_read_model.dart';
import 'package:prayer_times_tv/domain/update/rules/update_rules.dart';
import 'package:prayer_times_tv/infrastructure/platform/browser_bridge.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_channel.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_http.dart';
import 'package:prayer_times_tv/infrastructure/update/services/app_store_lookup_service.dart';

/// The app update, one check for every kind of copy:
/// - USB / Drive APK: the Updater (Updater.kt) reads [manifestUrl],
///   downloads, verifies (SHA-256) and installs the APK it names.
/// - Google Play copy: never self-updated (Play policy); Updater.kt reads
///   update.json only for the morning-prayer rule and asks Play's In-App
///   Updates API (PlayUpdate.kt) for a newer version → `inStore`.
/// - iPhone / iPad / Mac (App Store): never self-updated (Apple's rules); update.json
///   is read here for the morning-prayer rule and Apple's lookup
///   ([AppStoreLookupService]) gives the newest version → `inStore`.
/// - Web: reads the site's update.json and reloads a newer build.
/// [openStore] opens the store's own update (Play: its in-app update screen,
/// else the Play page; iOS: the App Store page found by the last check).
///
/// [manifestUrl] is update.json on Google Drive (fixed file id
/// 1LSt3wycu5MQF4kYpSrynFee8W9EoIiua, "anyone with the link"); a release
/// overwrites it and the APK in place (tool/push_drive.sh), keeping both ids.
/// Testing: `--dart-define=UPDATE_URL=http://10.0.2.2:8000/update.json`.
/// Empty turns remote update off in a build.
@LazySingleton(as: UpdateInterface)
class UpdateService extends BaseService implements UpdateInterface {
  UpdateService(this._channel, this._appStore);

  static const String manifestUrl = String.fromEnvironment(
    'UPDATE_URL',
    defaultValue: 'https://drive.usercontent.google.com/download?id=1LSt3wycu5MQF4kYpSrynFee8W9EoIiua&export=download&confirm=t',
  );

  static const String _defaultCountry = 'tr';
  static const String _userAgent = 'PrayerTimes';
  static const Duration _timeout = Duration(seconds: 15);

  final MethodChannel _channel;
  final AppStoreLookupService _appStore;
  String _storePage = CharConstants.empty;

  static bool get _mac =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

  static bool get _apple =>
      _mac || (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<UpdateCheckReadModel> check({required bool force}) async {
    if (_apple) {
      return guardOr(
        _askAppStore,
        const UpdateCheckReadModel(result: UpdateResultEnum.error),
      );
    }
    if (manifestUrl.isEmpty && !kIsWeb) {
      return const UpdateCheckReadModel(result: UpdateResultEnum.notConfigured);
    }
    return guardOr(
      () => _ask(force: force),
      const UpdateCheckReadModel(result: UpdateResultEnum.error),
    );
  }

  Future<UpdateCheckReadModel> _ask({required bool force}) async {
    final Map<String, String>? r = kIsWeb
        ? await BrowserBridge.checkUpdate(PlatformChannel.webVersionCode)
        : await _channel.invokeMapMethod<String, String>(
            'checkUpdate',
            <String, Object>{'url': manifestUrl, 'force': force},
          );
    final String raw = r?['result'] ?? CharConstants.empty;
    return UpdateCheckReadModel(
      result: switch (raw) {
        'none' => UpdateResultEnum.none,
        'installing' => UpdateResultEnum.installing,
        'needsPermission' => UpdateResultEnum.needsPermission,
        'blocked' => UpdateResultEnum.blocked,
        'inStore' => UpdateResultEnum.inStore,
        _ => UpdateResultEnum.error,
      },
      version: r?['version'] ?? CharConstants.empty,
      why: r?['why'] ?? UpdateRules.errorReason(raw),
      fajrRule: FajrRuleEnum.fromRemote(r?['fajrRule']),
      store: AppStoreEnum.values.asNameMap()[r?['store']] ?? AppStoreEnum.none,
    );
  }

  Future<UpdateCheckReadModel> _askAppStore() async {
    final Map<String, Object?>? me = await _channel
        .invokeMapMethod<String, Object?>('status');
    final String current = me?['version'] as String? ?? CharConstants.empty;
    final String bundleId = me?['appId'] as String? ?? CharConstants.empty;
    final FajrRuleEnum? fajr = await _fajrRule();
    final ({String version, String url})? newest = await _appStore.newest(
      bundleId,
      PlatformDispatcher.instance.locale.countryCode?.toLowerCase() ??
          _defaultCountry,
      mac: _mac,
    );
    if (newest == null || !UpdateRules.isNewer(newest.version, current)) {
      return UpdateCheckReadModel(
        result: newest == null ? UpdateResultEnum.error : UpdateResultEnum.none,
        fajrRule: fajr,
      );
    }
    _storePage = newest.url;
    return UpdateCheckReadModel(
      result: UpdateResultEnum.inStore,
      version: newest.version,
      fajrRule: fajr,
      store: AppStoreEnum.apple,
    );
  }

  Future<FajrRuleEnum?> _fajrRule() => guardOr(() async {
    if (manifestUrl.isEmpty) return null;
    final Object? m = jsonDecode(
      await PlatformHttp.getText(
        manifestUrl,
        userAgent: _userAgent,
        timeout: _timeout,
      ),
    );
    return m is Map<String, Object?>
        ? FajrRuleEnum.fromRemote(m['fajrRule'] as String?)
        : null;
  }, null);

  @override
  Future<bool> openStore() => guardOr(
    () async =>
        await _channel.invokeMethod<bool>('openStore', <String, String>{
          'url': _storePage,
        }) ??
        false,
    false,
  );
}
