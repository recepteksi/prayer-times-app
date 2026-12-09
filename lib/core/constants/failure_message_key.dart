/// The stable keys a `Failure` carries; the presentation edge turns each into
/// words from the ARB files.
abstract final class FailureMessageKey {
  static const String network = 'failure_network';
  static const String storage = 'failure_storage';
  static const String placeNeedsInternet = 'failure_place_needs_internet';
  static const String updateNotConfigured = 'failure_update_not_configured';
  static const String locationDenied = 'failure_location_denied';
  static const String locationOff = 'failure_location_off';
  static const String locationUnavailable = 'failure_location_unavailable';
  static const String locationOutside = 'failure_location_outside';
}
