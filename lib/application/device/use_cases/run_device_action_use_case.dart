import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/device/enums/device_action_enum.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';

/// Runs a menu action on the TV and answers its status afterwards.
@injectable
final class RunDeviceActionUseCase {
  const RunDeviceActionUseCase(this._device);

  final DeviceInterface _device;

  Future<DeviceStatusReadModel> call(DeviceActionEnum action) async {
    await _device.run(action);
    return _device.status();
  }
}
