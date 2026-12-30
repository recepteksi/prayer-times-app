import 'package:either_dart/either.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/failure_message_key.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/device/enums/location_result_enum.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_location_read_model.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/interfaces/places_repository_interface.dart';
import 'package:prayer_times_tv/domain/place/interfaces/zones_interface.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';

/// "Use my location": the phone's position (asking for the permission when
/// needed) → the nearest Diyanet place in the world. The position stays on
/// the device. A place whose clock is not the phone's own right now is passed
/// over while another is near: next to a border the nearest town may be in
/// the other country. Fails with why: permission denied, location off, no
/// position, or no place near.
@injectable
final class LocatePlaceUseCase {
  const LocatePlaceUseCase(this._device, this._places, this._zones);

  final DeviceInterface _device;
  final PlacesRepositoryInterface _places;
  final ZonesInterface _zones;

  Future<Either<Failure, PlaceEntity>> call() async {
    final DeviceLocationReadModel here = await _device.location();
    final String? why = switch (here.result) {
      LocationResultEnum.found => null,
      LocationResultEnum.denied => FailureMessageKey.locationDenied,
      LocationResultEnum.off => FailureMessageKey.locationOff,
      LocationResultEnum.unavailable => FailureMessageKey.locationUnavailable,
    };
    if (why != null) return Left<Failure, PlaceEntity>(UnavailableFailure(why));
    await _zones.load();
    final DateTime now = DateTime.now();
    final List<PlaceEntity> all = await _places.located();
    PlaceEntity? near(Iterable<PlaceEntity> places) => PlaceRules.nearest(
      places,
      latitude: here.latitude,
      longitude: here.longitude,
    );
    final PlaceEntity? place =
        near(
          all.where(
            (PlaceEntity p) => _zones.offset(p.zone, now) == now.timeZoneOffset,
          ),
        ) ??
        near(all);
    return place == null
        ? const Left<Failure, PlaceEntity>(
            UnavailableFailure(FailureMessageKey.locationOutside),
          )
        : Right<Failure, PlaceEntity>(place);
  }
}
