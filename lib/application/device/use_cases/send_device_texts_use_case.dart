import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';

/// Hands the Android side its words in the board's language.
@injectable
final class SendDeviceTextsUseCase {
  const SendDeviceTextsUseCase(this._device);

  final DeviceInterface _device;

  void call(Map<String, String> texts) => _device.sendTexts(texts);
}
