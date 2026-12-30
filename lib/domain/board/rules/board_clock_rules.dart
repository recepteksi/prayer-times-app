/// The board's time: the wall clock of the chosen place, kept as a UTC-form
/// `DateTime` ([wall]), never the device's own zone, which may be wrong on a
/// TV. Turkey has used UTC+3 all year since 2016 ([turkeyOffset], [turkey]).
/// Two wall times are not the time that passes between them when the clocks
/// change in between: `ReadClockUseCase` gives that.
/// [demoDayOffset] (screenshot builds only, `--dart-define=DEMO_DAY_OFFSET=2`)
/// shows another day; always 0 in the normal build. Before [firstValidYear]
/// the TV's clock was never set.
abstract final class BoardClockRules {
  static const Duration turkeyOffset = Duration(hours: 3);
  static const int demoDayOffset = int.fromEnvironment('DEMO_DAY_OFFSET');
  static const int firstValidYear = 2026;

  static DateTime wall(DateTime instant, Duration offset) =>
      instant.toUtc().add(offset + const Duration(days: demoDayOffset));

  static DateTime instant(DateTime wall, Duration offset) =>
      wall.subtract(offset + const Duration(days: demoDayOffset));

  static DateTime turkey(DateTime instant) => wall(instant, turkeyOffset);
}
