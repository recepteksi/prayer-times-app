/// Asks a web server for the time: how far the device clock is behind it
/// (`NetworkTimeRules.offset`), or null when offline or the answer is too
/// slow or unreadable. Never throws.
abstract interface class NetworkTimeInterface {
  Future<Duration?> offset();
}
