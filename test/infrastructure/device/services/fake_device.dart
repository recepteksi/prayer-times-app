import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_rest/screen_rest.dart';

/// A device behind our plugins, in the board's own words. [answer] gets
/// `status`, `filesDir`, `isOnline`, `takeLink`, `location`, `rest` (with the
/// milliseconds to the wake), `awake`, `allowScreenOff`, `releaseScreenOff`,
/// `setKeepScreenOn`, `setAutoStart`, `setHomeMode`, `openOtherApps`,
/// `setTexts`, `openOverlaySettings`, `openInstallSettings`, `openSettings`
/// (`date` or `all`), `openStore` and `checkUpdate`.
///
/// `status` is one map (`tv`, `autoStart`, `canOpen`, `homeMode`,
/// `keepScreenOn`, `tvSleepMs`, `version`, `lowRam`, `selfUpdate`,
/// `canInstall`, `canLocate`, `screenOffMissing`); null is a device that does
/// not answer. [broken]: channels that fail.
void fakeDevice(
  Future<Object?> Function(MethodCall call) answer, {
  Set<String> broken = const <String>{},
}) {
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  Future<Map<Object?, Object?>> status() async =>
      await answer(const MethodCall('status')) as Map<Object?, Object?>? ??
      (throw MissingPluginException());
  Future<Object?> say(String method, [Object? arguments]) =>
      answer(MethodCall(method, arguments));

  final Map<String, Future<Object?> Function(MethodCall)> channels =
      <String, Future<Object?> Function(MethodCall)>{
        'app_host': (MethodCall c) async {
          if (c.method == 'online') return say('isOnline');
          if (c.method != 'info') return answer(c);
          final Map<Object?, Object?> s = await status();
          return <String, Object?>{
            'id': 'test',
            'version': s['version'] ?? '',
            'tv': s['tv'] != false,
            'lowRam': s['lowRam'] == true,
            'sleepMs': s['tvSleepMs'] ?? 0,
            'keepScreenOn': s['keepScreenOn'] != false,
          };
        },
        'open_on_wake': (MethodCall c) async => switch (c.method) {
          'status' => await status().then(
            (Map<Object?, Object?> s) => <String, bool>{
              'enabled': s['autoStart'] != false,
              'allowed': s['canOpen'] != false,
            },
          ),
          'homeMode' => await status().then(
            (Map<Object?, Object?> s) => <String, bool>{
              'available': true,
              'on': s['homeMode'] == true,
            },
          ),
          'enable' => await say('setAutoStart', true),
          'disable' => await say('setAutoStart', false),
          'describe' => await say('setTexts', c.arguments),
          'leave' => await say('openOtherApps', c.arguments),
          'requestPermission' => await say('openOverlaySettings'),
          _ => await answer(c),
        },
        'self_update': (MethodCall c) async => switch (c.method) {
          'status' => await status().then(
            (Map<Object?, Object?> s) => <String, bool>{
              'byApp': s['selfUpdate'] != false,
              'canInstall': s['canInstall'] != false,
            },
          ),
          'check' => await say('checkUpdate', c.arguments),
          'requestPermission' => await say('openInstallSettings'),
          _ => await answer(c),
        },
        'rough_location': (MethodCall c) async => c.method == 'available'
            ? (await status())['canLocate'] == true
            : await say('location'),
      };
  channels.forEach((String name, Future<Object?> Function(MethodCall) f) {
    messenger.setMockMethodCallHandler(
      MethodChannel(name),
      broken.contains(name)
          ? (MethodCall c) async => throw PlatformException(code: name)
          : f,
    );
  });
  ScreenRestPlatform.instance = _FakeRest(say, () async {
    if (broken.contains('screen_rest')) throw PlatformException(code: 'rest');
    return (await status())['screenOffMissing'] == true;
  });
}

class _FakeRest extends ScreenRestPlatform {
  _FakeRest(this._say, this._missing);

  final Future<Object?> Function(String method, [Object? arguments]) _say;
  final Future<bool> Function() _missing;

  @override
  Stream<RestEvent> get events => const Stream<RestEvent>.empty();

  @override
  Future<RestSupport> support() async => RestSupport(
    screenOff: await _missing() ? RestAbility.needsPermission : RestAbility.yes,
    wake: RestAbility.yes,
    exactWake: true,
  );

  @override
  Future<void> rest(Duration duration, Duration screenOffAfter) =>
      _say('rest', duration.inMilliseconds);

  @override
  Future<void> interrupt() => _say('awake');

  @override
  Future<void> cancel() => _say('cancelRest');

  @override
  Future<bool> requestScreenOff(String explanation) async {
    await _say('allowScreenOff', explanation);
    return true;
  }

  @override
  Future<void> releaseScreenOff() => _say('releaseScreenOff');
}
