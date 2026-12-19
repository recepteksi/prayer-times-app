import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';
import 'package:prayer_times_tv/infrastructure/device/services/device_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel channel = MethodChannel('test/device');

  Future<DeviceStatusReadModel> statusWith(Map<String, Object?> m) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async => m);
    return DeviceService(channel).status();
  }

  test('a low-memory TV is reported as such', () async {
    expect(
      (await statusWith(<String, Object?>{'lowRam': true})).lowRam,
      isTrue,
    );
  });

  test(
    'an older app side without the flag counts as not low on memory',
    () async {
      expect((await statusWith(<String, Object?>{'tv': true})).lowRam, isFalse);
    },
  );
}
