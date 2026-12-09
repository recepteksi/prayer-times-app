import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';

/// What the TV reports now (auto-start, home mode, install permission,
/// version).
@injectable
final class ReadDeviceStatusUseCase {
  const ReadDeviceStatusUseCase(this._device);

  final DeviceInterface _device;

  Future<DeviceStatusReadModel> call() => _device.status();
}
