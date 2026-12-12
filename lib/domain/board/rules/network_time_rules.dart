/// The real time from the internet, for a TV whose own clock is wrong (the
/// board cannot set the device clock, so it keeps an offset to add to it).
///
/// A web server's `Date` header (RFC 1123, whole seconds, UTC) is read once a
/// [checkGap] at most — each new minute and on app lifecycle changes; in a
/// browser at most once a [checkGapWeb] (every request reaches our own site).
/// [offset] puts the server's second in the middle of the round trip; an
/// answer slower than [maxRoundTrip] is too vague and is dropped. [settle]
/// keeps the current offset while a new one is within [tolerance], so a
/// correct device clock stays exactly as it is (the header has 1 s steps).
/// [parseHttpDate]: "Sat, 12 Dec 2026 15:04:19 GMT" → UTC; null for any other
/// form. [offset]: how far the device clock is behind the server (positive =
/// behind); null when the round trip was too slow to trust.
abstract final class NetworkTimeRules {
  static const Duration checkGap = Duration(seconds: 30);
  static const Duration checkGapWeb = Duration(minutes: 10);
  static const Duration timeout = Duration(seconds: 5);
  static const Duration maxRoundTrip = Duration(seconds: 3);
  static const Duration tolerance = Duration(milliseconds: 1500);
  static const Duration _halfSecond = Duration(milliseconds: 500);

  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static final RegExp _date = RegExp(
    r'^\w{3}, (\d{1,2}) (\w{3}) (\d{4}) (\d{2}):(\d{2}):(\d{2}) GMT$',
  );

  static DateTime? parseHttpDate(String text) {
    final RegExpMatch? m = _date.firstMatch(text.trim());
    if (m == null) return null;
    final int month = _months.indexOf(m[2]!) + 1;
    if (month == 0) return null;
    return DateTime.utc(
      int.parse(m[3]!),
      month,
      int.parse(m[1]!),
      int.parse(m[4]!),
      int.parse(m[5]!),
      int.parse(m[6]!),
    );
  }

  static Duration? offset({
    required DateTime server,
    required DateTime sent,
    required DateTime received,
  }) {
    final Duration trip = received.difference(sent);
    if (trip.isNegative || trip > maxRoundTrip) return null;
    final DateTime middle = sent.add(trip ~/ 2);
    return server.add(_halfSecond).difference(middle);
  }

  static Duration settle(Duration current, Duration measured) =>
      (measured - current).abs() < tolerance ? current : measured;
}
