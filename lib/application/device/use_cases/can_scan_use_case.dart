import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';

/// Whether this device can read a TV's code with a camera inside the app
/// (phones, tablets, Macs and browsers; the TVs show the code instead).
@injectable
final class CanScanUseCase {
  const CanScanUseCase(this._device);

  final DeviceInterface _device;

  bool call() => _device.canScan;
}
