import 'source_file.dart';

/// No magic literals: an empty string, a bare number anywhere in `lib/` (`0`,
/// `1`, `2` are `ValueConstants.zero` / `one` / `two`; anything else gets a
/// name — owner 2026-12-19, as in Recipely), a colour hex outside the palette
/// (rule 7).
///
/// Holders of named values — `core/constants/`, `*_rules.dart`,
/// `presentation/base/ui/values/`, and the board's drawings on its fixed
/// 1280×720 canvas (`widgets/canvas/`, where a number is a position) — are
/// where the literals are allowed to be written, and a line that IS a
/// declaration names its own number (a `static const`, a top-level `const`,
/// an enum value such as `fast(1.5),`). A hex in
/// infrastructure is data being parsed, not a colour being chosen.
List<String> literalRules(List<SourceFile> lib) {
  final List<String> problems = <String>[];

  for (final SourceFile file in lib) {
    if (_holdsValues(file.path)) continue;

    for (int i = 0; i < file.lines.length; i++) {
      final String line = file.lines[i];
      final String code = file.code[i];
      final String where = '${file.path}:${i + 1}';

      if ((line.contains("''") || line.contains('""')) &&
          !line.trimLeft().startsWith('//') &&
          !file.path.endsWith('char_constants.dart')) {
        problems.add('$where  empty string — use CharConstants.empty');
      }
      final RegExpMatch? number = _number.firstMatch(code);
      if (number != null &&
          !_isDeclaration(line) &&
          !file.isUnder('lib/presentation/debug/')) {
        problems.add(
          '$where  bare number ${number[0]} — name it in base/ui/values/ or core/constants/',
        );
      }
      if (file.isUnder('lib/presentation/') &&
          !file.path.endsWith('app_palette.dart') &&
          _hex.hasMatch(code)) {
        problems.add('$where  colour literal — read it from AppPalette');
      }
    }
  }
  return problems;
}

final RegExp _number = RegExp(r'(?<![\w.$])\d+(\.\d+)?(?![\w.])');

final RegExp _hex = RegExp('0x[0-9A-Fa-f]{6,8}');

bool _holdsValues(String path) =>
    path.contains('core/constants/') ||
    (path.contains('/rules/') && path.endsWith('_rules.dart')) ||
    path.contains('base/ui/values/') ||
    path.contains('/widgets/canvas/');

bool _isDeclaration(String line) {
  final String trimmed = line.trimLeft();
  return trimmed.startsWith('static const') ||
      RegExp(r'^const \w+ \w+ =').hasMatch(trimmed) ||
      RegExp(r'^\w+\([\d.]+\)[,;]$').hasMatch(trimmed) ||
      trimmed.startsWith('//');
}
