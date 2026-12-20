import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/device/enums/scan_result_enum.dart';

/// What the phone's camera read: the code's [text] when [result] is
/// [ScanResultEnum.found]; otherwise why there is none.
final class DeviceScanReadModel extends BaseReadModel {
  const DeviceScanReadModel({
    required this.result,
    this.text = CharConstants.empty,
  });

  static const DeviceScanReadModel unavailable = DeviceScanReadModel(
    result: ScanResultEnum.unavailable,
  );

  final ScanResultEnum result;
  final String text;

  @override
  List<Object?> get props => <Object?>[result, text];
}
