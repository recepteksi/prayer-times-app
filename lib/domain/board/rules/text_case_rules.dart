/// Upper case the Turkish way: `toUpperCase` turns "i" into "I", but in
/// Turkish (and Azerbaijani) "i" becomes "İ" and "ı" becomes "I".
abstract final class TextCaseRules {
  static String upperTurkish(String text) =>
      text.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
}
