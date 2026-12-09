/// The board's time. Turkey has used UTC+3 all year since 2016; using it
/// explicitly keeps the board right even when the TV's time zone is wrong.
/// [demoDayOffset] (screenshot builds only, `--dart-define=DEMO_DAY_OFFSET=2`)
/// shows another day; always 0 in the normal build. Before [firstValidYear]
/// the TV's clock was never set.
abstract final class BoardClockRules {
  static const int utcOffsetHours = 3;
  static const int demoDayOffset = int.fromEnvironment('DEMO_DAY_OFFSET');
  static const int firstValidYear = 2026;

  static DateTime turkey(DateTime instant) => instant.toUtc().add(
    const Duration(hours: utcOffsetHours, days: demoDayOffset),
  );
}
