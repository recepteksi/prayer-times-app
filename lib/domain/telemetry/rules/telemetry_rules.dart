/// The ping goes [firstPingAfter] start (the TV's version is known by then),
/// then every [pingEvery].
abstract final class TelemetryRules {
  static const Duration firstPingAfter = Duration(minutes: 1);
  static const Duration pingEvery = Duration(hours: 24);
}
