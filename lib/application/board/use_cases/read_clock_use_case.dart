import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/board/rules/board_clock_rules.dart';
import 'package:prayer_times_tv/domain/place/interfaces/zones_interface.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';

/// The chosen place's wall clock. [call]: its time at `instant`. [offset]:
/// how far it is ahead of UTC then. [change]: how much the clocks jump
/// between two of its wall times (an hour on a night of daylight saving, else
/// zero): the time that really passes is their difference minus this, so a
/// countdown and a wake alarm are right on that night too.
@injectable
final class ReadClockUseCase {
  const ReadClockUseCase(this._settings, this._zones);

  final SettingsRepositoryInterface _settings;
  final ZonesInterface _zones;

  DateTime call(DateTime instant) =>
      BoardClockRules.wall(instant, offset(instant));

  Duration offset(DateTime instant) =>
      _zones.offset(_settings.read().place.zone, instant);

  Duration change(DateTime from, DateTime to) => _at(to) - _at(from);

  Duration _at(DateTime wall) {
    final Duration near = offset(BoardClockRules.instant(wall, offset(wall)));
    return offset(BoardClockRules.instant(wall, near));
  }
}
