import 'dart:math';

/// The announcement's limits and the phone link.
///
/// [maxLength] characters and [maxLines] lines still fit the 1280×720 board
/// in readable type (the site holds the same limits). A TV linked to phones
/// asks the site every [checkEvery]: often enough that a phone's change
/// shows within minutes, rare enough for the site's free store. A code ([newCode]) is
/// [codeLength] characters of [alphabet] (no 0/O, 1/I/L), random enough that
/// it cannot be guessed; [spaced] shows it in two halves. [clean] cuts a text
/// to the limits: at most [maxLines] lines, [maxLength] characters, no space
/// at the ends.
abstract final class AnnouncementRules {
  static const int maxLength = 400;
  static const int maxLines = 8;
  static const Duration checkEvery = Duration(minutes: 5);
  static const int codeLength = 10;
  static const String alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  static String newCode([Random? random]) {
    final Random r = random ?? Random.secure();
    return String.fromCharCodes(
      List<int>.generate(
        codeLength,
        (_) => alphabet.codeUnitAt(r.nextInt(alphabet.length)),
      ),
    );
  }

  static String spaced(String code) => code.length == codeLength
      ? '${code.substring(0, codeLength ~/ 2)} ${code.substring(codeLength ~/ 2)}'
      : code;

  static String clean(String text) {
    final String lines = text
        .replaceAll('\r\n', '\n')
        .split('\n')
        .take(maxLines)
        .join('\n')
        .trim();
    return lines.length > maxLength
        ? lines.substring(0, maxLength).trim()
        : lines;
  }
}
