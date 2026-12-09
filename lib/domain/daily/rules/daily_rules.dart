/// Reading a verse reference ("Bakara 2/255" or "2 / 153-157") as surah,
/// first ayah and last ayah; null when the reference names no ayah.
abstract final class DailyRules {
  static (int, int, int)? verseRange(String reference) {
    final RegExpMatch? m = RegExp(r'(\d+)\s*/\s*(\d+)(?:\s*-\s*(\d+))?')
        .firstMatch(reference);
    if (m == null) return null;
    final int from = int.parse(m[2]!);
    return (int.parse(m[1]!), from, int.parse(m[3] ?? m[2]!));
  }
}
