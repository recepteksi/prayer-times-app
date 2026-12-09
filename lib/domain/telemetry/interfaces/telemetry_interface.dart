/// The anonymous usage ping to the site's log: a random install id, the app
/// version, the chosen place and look — nothing about the owner. [ping] never
/// fails and never blocks the board; `firstOpen` marks the first ping of a
/// start ("app_open").
abstract interface class TelemetryInterface {
  Future<void> ping({
    required bool firstOpen,
    required String installId,
    required String version,
    required String place,
    required String design,
    required String colors,
    required String font,
  });
}
