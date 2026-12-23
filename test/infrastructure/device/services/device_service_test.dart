import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/device/enums/device_action_enum.dart';
import 'package:prayer_times_tv/domain/device/enums/location_result_enum.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';
import 'package:prayer_times_tv/domain/update/enums/app_store_enum.dart';
import 'package:prayer_times_tv/infrastructure/device/services/device_service.dart';

import 'fake_device.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final DeviceService device = DeviceService();
  final List<MethodCall> calls = <MethodCall>[];

  void answer(
    Map<String, Object?> answers, {
    Set<String> broken = const <String>{},
  }) => fakeDevice((MethodCall c) async {
    if (c.method != 'status') calls.add(c);
    return answers[c.method];
  }, broken: broken);

  Future<DeviceStatusReadModel> statusWith(
    Map<String, Object?> m, {
    Set<String> broken = const <String>{},
  }) {
    answer(<String, Object?>{'status': m}, broken: broken);
    return device.status();
  }

  setUp(calls.clear);
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('a low-memory TV is reported as such', () async {
    expect(
      (await statusWith(<String, Object?>{'lowRam': true})).lowRam,
      isTrue,
    );
    expect((await statusWith(<String, Object?>{'tv': true})).lowRam, isFalse);
  });

  test('a TV tells its choices and what is missing', () async {
    final DeviceStatusReadModel s = await statusWith(<String, Object?>{
      'autoStart': false,
      'canOpen': false,
      'homeMode': true,
      'keepScreenOn': false,
      'tvSleepMs': 60000,
      'version': '1.23.0',
      'screenOffMissing': true,
    });
    expect(
      (s.tv, s.autoStart, s.canOpen, s.homeMode),
      (true, false, false, true),
    );
    expect((s.keepScreenOn, s.tvSleep), (false, const Duration(minutes: 1)));
    expect((s.version, s.screenOffMissing), ('1.23.0', true));
    expect((s.selfUpdate, s.store), (true, AppStoreEnum.none));
  });

  test('a copy from Google Play is updated by Play', () async {
    final DeviceStatusReadModel s = await statusWith(<String, Object?>{
      'tv': false,
      'selfUpdate': false,
      'canInstall': false,
    });
    expect((s.selfUpdate, s.store), (false, AppStoreEnum.play));
  });

  // 1.10.3: one question that threw made every Play phone a TV.
  for (final String broken in <String>[
    'open_on_wake',
    'self_update',
    'rough_location',
    'screen_rest',
  ]) {
    test('a phone stays a phone when $broken fails', () async {
      final DeviceStatusReadModel s = await statusWith(
        <String, Object?>{'tv': false, 'version': '1.23.0'},
        broken: <String>{broken},
      );
      expect((s.tv, s.version, s.autoStart), (false, '1.23.0', false));
    });
  }

  test('a device that does not answer is unknown', () async {
    answer(const <String, Object?>{});
    expect(await device.status(), DeviceStatusReadModel.unknown);
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    expect(await device.status(), DeviceStatusReadModel.unknown);
  });

  test('an iPhone or a Mac has no TV rows and the App Store', () async {
    for (final TargetPlatform p in <TargetPlatform>[
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    ]) {
      debugDefaultTargetPlatformOverride = p;
      final DeviceStatusReadModel s = await statusWith(<String, Object?>{
        'tv': false,
        'canLocate': true,
      });
      expect(
        (s.tv, s.autoStart, s.canOpen, s.selfUpdate, s.canLocate),
        (false, false, true, false, false),
      );
      expect(s.store, AppStoreEnum.apple);
    }
  });

  test('the watcher and the home choice speak the board language', () async {
    answer(const <String, Object?>{});
    device.sendTexts(<String, String>{
      'watchNotice': 'Kendi açılır',
      'watchChannel': 'Otomatik açılış',
      'homeChooser': 'Ana ekran',
      'screenOffExplain': 'Ekranı kapatır',
    });
    await pumpEventQueue();
    expect(calls.single.arguments, <String, String>{
      'title': '',
      'text': 'Kendi açılır',
      'channel': 'Otomatik açılış',
    });
    await device.run(DeviceActionEnum.openOtherApps);
    expect(calls.last.arguments, <String, String>{'chooser': 'Ana ekran'});
    await device.run(DeviceActionEnum.screenOffAllow);
    expect(calls.last.arguments, 'Ekranı kapatır');
  });

  test('a rest is Android\'s, and lasts until the wake', () async {
    answer(const <String, Object?>{});
    await device.rest(const Duration(hours: 6));
    expect(calls.single.arguments, const Duration(hours: 6).inMilliseconds);
    await device.awake();
    expect(calls.last.method, 'awake');
    calls.clear();
    await device.rest(const Duration(seconds: 5));
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await device.rest(const Duration(hours: 6));
    await device.awake();
    expect(calls, isEmpty);
  });

  test(
    'no rest chosen gives the screen power back and ends the wake',
    () async {
      answer(const <String, Object?>{});
      await device.run(DeviceActionEnum.screenOffRelease);
      expect(calls.map((MethodCall c) => c.method), <String>[
        'cancelRest',
        'releaseScreenOff',
      ]);
    },
  );

  test('only a pairing link is taken', () async {
    answer(<String, Object?>{'takeLink': 'prayertimes://pair/v1.a.b.c'});
    expect(await device.takeLink(), 'prayertimes://pair/v1.a.b.c');
    answer(<String, Object?>{'takeLink': 'https://example.com/pair/x'});
    expect(await device.takeLink(), isNull);
  });

  test('a position, a refusal and no answer', () async {
    answer(<String, Object?>{
      'location': <String, Object?>{'result': 'found', 'lat': 41, 'lon': 29.2},
    });
    expect((await device.location()).longitude, 29.2);
    answer(<String, Object?>{
      'location': <String, Object?>{'result': 'denied'},
    });
    expect((await device.location()).result, LocationResultEnum.denied);
    answer(const <String, Object?>{});
    expect((await device.location()).result, LocationResultEnum.unavailable);
    expect(await device.isOnline(), isTrue);
  });
}
