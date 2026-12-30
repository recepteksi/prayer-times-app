import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/application/board/use_cases/read_clock_use_case.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/infrastructure/place/services/zones_service.dart';

final class _Settings implements SettingsRepositoryInterface {
  _Settings(this.zone);

  final String zone;

  @override
  BoardSettingsReadModel read() => BoardSettingsReadModel.defaults.copyWith(
    place: PlaceEntity(
      diyanetId: 1,
      district: 'X',
      province: '',
      country: zone.isEmpty ? '' : 'XX',
      zone: zone,
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ZonesService zones = ZonesService();
  setUpAll(zones.load);
  ReadClockUseCase at(String zone) => ReadClockUseCase(_Settings(zone), zones);

  test("the board shows the chosen city's own clock", () {
    final DateTime winter = DateTime.utc(2027, 1, 10, 12);
    final DateTime summer = DateTime.utc(2027, 7, 10, 12);
    expect(at('')(winter), DateTime.utc(2027, 1, 10, 15));
    expect(at('')(summer), DateTime.utc(2027, 7, 10, 15));
    expect(at('Europe/Berlin')(winter), DateTime.utc(2027, 1, 10, 13));
    expect(at('Europe/Berlin')(summer), DateTime.utc(2027, 7, 10, 14));
    expect(at('America/New_York')(winter), DateTime.utc(2027, 1, 10, 7));
    expect(at('Asia/Kolkata')(winter), DateTime.utc(2027, 1, 10, 17, 30));
  });

  test('the night the clocks change: how far they jump', () {
    final ReadClockUseCase berlin = at('Europe/Berlin');
    Duration jump(DateTime a, DateTime b) => berlin.change(a, b);
    final DateTime spring = DateTime.utc(2027, 3, 27, 21);
    expect(
      jump(spring, DateTime.utc(2027, 3, 28, 5, 20)),
      const Duration(hours: 1),
    );
    expect(
      jump(DateTime.utc(2027, 10, 30, 21), DateTime.utc(2027, 10, 31, 5, 30)),
      const Duration(hours: -1),
    );
    expect(jump(spring, DateTime.utc(2027, 3, 27, 23)), Duration.zero);
    expect(
      at('').change(spring, DateTime.utc(2027, 3, 28, 5, 20)),
      Duration.zero,
    );
  });
}
