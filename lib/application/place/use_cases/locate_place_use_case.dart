import 'package:either_dart/either.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/failure_message_key.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/device/enums/location_result_enum.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_location_read_model.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/interfaces/places_repository_interface.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';

/// "Use my location": the phone's position (asking for the permission when
/// needed) → the nearest Diyanet district. The position stays on the device.
/// Fails with why: permission denied, location off, no position, or no
/// district near (abroad).
@injectable
final class LocatePlaceUseCase {
  const LocatePlaceUseCase(this._device, this._places);

  final DeviceInterface _device;
  final PlacesRepositoryInterface _places;

  Future<Either<Failure, PlaceEntity>> call() async {
    final DeviceLocationReadModel here = await _device.location();
    final String? why = switch (here.result) {
      LocationResultEnum.found => null,
      LocationResultEnum.denied => FailureMessageKey.locationDenied,
      LocationResultEnum.off => FailureMessageKey.locationOff,
      LocationResultEnum.unavailable => FailureMessageKey.locationUnavailable,
    };
    if (why != null) return Left<Failure, PlaceEntity>(UnavailableFailure(why));
    final PlaceEntity? place = PlaceRules.nearest(
      await _places.located(),
      latitude: here.latitude,
      longitude: here.longitude,
    );
    return place == null
        ? const Left<Failure, PlaceEntity>(
            UnavailableFailure(FailureMessageKey.locationOutside),
          )
        : Right<Failure, PlaceEntity>(place);
  }
}
