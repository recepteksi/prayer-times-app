import 'package:prayer_times_tv/core/constants/char_constants.dart';

/// When the board looks for an update by itself: first [firstCheckAfter]
/// start, then every [checkEvery] (after a failure [retryAfter]), never
/// within [quietMinutes] of a prayer time (installing restarts the board),
/// and a cancelled install may be retried after [installTimeout].
/// [nearPrayer] tells whether `nowMinutes` is that close to one of `day`'s
/// times. [isNewer] compares two version names part by part ("1.10.0" is
/// newer than "1.9.3"; a "+build" suffix and non-digits are ignored; an
/// unreadable or empty `latest` is never newer). [errorReason] is the part
/// after "error:" in the device's answer ("error:IOException" → "IOException"),
/// shown with a failed check; empty for any other answer.
abstract final class UpdateRules {
  static const Duration firstCheckAfter = Duration(minutes: 3);
  static const Duration checkEvery = Duration(hours: 12);
  static const Duration retryAfter = Duration(hours: 1);
  static const Duration installTimeout = Duration(minutes: 10);
  static const int quietMinutes = 15;

  static const String _errorMark = 'error:';
  static const String _buildMark = '+';
  static const String _partMark = '.';
  static final RegExp _digits = RegExp(r'\d+');

  static bool isNewer(String latest, String current) {
    final List<int> a = _parts(latest);
    final List<int> b = _parts(current);
    if (a.isEmpty) return false;
    for (int i = 0; i < a.length || i < b.length; i++) {
      final int x = i < a.length ? a[i] : 0;
      final int y = i < b.length ? b[i] : 0;
      if (x != y) return x > y;
    }
    return false;
  }

  static List<int> _parts(String version) => version
      .split(_buildMark)
      .first
      .split(_partMark)
      .map((String p) => _digits.firstMatch(p)?.group(0))
      .whereType<String>()
      .map(int.parse)
      .toList();

  static String errorReason(String answer) => answer.startsWith(_errorMark)
      ? answer.substring(_errorMark.length)
      : CharConstants.empty;

  static bool nearPrayer(List<int> day, int nowMinutes) =>
      day.any((int m) => (m - nowMinutes).abs() < quietMinutes);
}
