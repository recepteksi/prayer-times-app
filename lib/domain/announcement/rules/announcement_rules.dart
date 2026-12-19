/// The announcement's limits.
///
/// [maxLength] characters and [maxLines] lines still fit the 1280×720 board
/// in readable type (the phone's editor holds the same limits). [clean] cuts a
/// text to them: at most [maxLines] lines, [maxLength] characters, no space at
/// the ends.
abstract final class AnnouncementRules {
  static const int maxLength = 400;
  static const int maxLines = 8;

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
