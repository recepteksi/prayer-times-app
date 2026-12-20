import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_scan_read_model.dart';

/// Reads a code with the phone's own camera inside the app ([canScan]: only
/// the Android and iPhone/iPad apps have one).
@injectable
final class ScanCodeUseCase {
  const ScanCodeUseCase(this._device);

  final DeviceInterface _device;

  bool get canScan => _device.canScan;

  Future<DeviceScanReadModel> call() => _device.scan();
}
