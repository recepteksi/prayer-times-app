import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';

/// One reciter's recitations on this device.
///
/// [total] files have to be downloaded (0 = everything is inside the app,
/// [bundled]); [onDevice] of them are; [bytes] is the space they take;
/// [received] counts the bytes of the file being downloaded; [error] is why
/// the last download stopped.
final class VoiceStateReadModel extends BaseReadModel {
  const VoiceStateReadModel({
    required this.total,
    required this.onDevice,
    required this.bytes,
    this.downloading = false,
    this.received = ValueConstants.zero,
    this.error,
  });

  static const VoiceStateReadModel none = VoiceStateReadModel(
    total: ValueConstants.zero,
    onDevice: ValueConstants.zero,
    bytes: ValueConstants.zero,
  );

  final int total;
  final int onDevice;
  final int bytes;
  final bool downloading;
  final int received;
  final String? error;

  bool get bundled => total == ValueConstants.zero;

  bool get complete => onDevice >= total;

  @override
  List<Object?> get props => <Object?>[
    total,
    onDevice,
    bytes,
    downloading,
    received,
    error,
  ];
}
