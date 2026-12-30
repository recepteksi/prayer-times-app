/// The world's time zones. [load] reads the zone data (needed before a place
/// abroad is shown; asking again costs nothing). [offset] is how far `zone`'s
/// clock is ahead of UTC at `instant`, daylight saving included: UTC+3 all
/// year for an empty zone (Türkiye), the device's own when the zone is
/// unknown.
abstract interface class ZonesInterface {
  Future<void> load();

  Duration offset(String zone, DateTime instant);
}
