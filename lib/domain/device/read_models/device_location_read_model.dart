import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/device/enums/location_result_enum.dart';

/// The phone's approximate position ([latitude], [longitude] in degrees) when
/// [result] is [LocationResultEnum.found]; otherwise why there is none.
final class DeviceLocationReadModel extends BaseReadModel {
  const DeviceLocationReadModel({
    required this.result,
    this.latitude = ValueConstants.zeroDouble,
    this.longitude = ValueConstants.zeroDouble,
  });

  static const DeviceLocationReadModel unavailable = DeviceLocationReadModel(
    result: LocationResultEnum.unavailable,
  );

  final LocationResultEnum result;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => <Object?>[result, latitude, longitude];
}
