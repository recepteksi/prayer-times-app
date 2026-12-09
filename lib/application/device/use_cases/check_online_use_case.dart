import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';

/// Whether the TV has internet now (the board touches the network only then).
@injectable
final class CheckOnlineUseCase {
  const CheckOnlineUseCase(this._device);

  final DeviceInterface _device;

  Future<bool> call() => _device.isOnline();
}
