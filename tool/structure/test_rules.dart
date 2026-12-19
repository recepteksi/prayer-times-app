import 'dart:convert';
import 'dart:io';

/// Tests look up words through `strings`, never as typed text: a label typed
/// in a test breaks when the ARB text changes and hides which key it meant.
/// A `find.text`, `find.textContaining` or `find.byTooltip` with a quoted
/// string that is (part of) a text in the ARB files is a problem; data such
/// as a place name or a surah name is not in them, so it passes. A short
/// word counts only as a whole text or its start ("open" is inside many).
List<String> testRules() {
  final Set<String> texts = <String>{
    for (final String f in <String>['app_tr.arb', 'app_en.arb'])
      ...(jsonDecode(
            File('lib/presentation/base/ui/values/l10n/arb/$f')
                .readAsStringSync(),
          ) as Map<String, Object?>).entries
          .where((MapEntry<String, Object?> e) => !e.key.startsWith('@'))
          .map((MapEntry<String, Object?> e) => '${e.value}'),
  };
  final RegExp find = RegExp(
    r"find\.(?:text|textContaining|byTooltip)\(\s*'([^'$]{3,})'",
  );
  return <String>[
    for (final File f in Directory(
      'test',
    ).listSync(recursive: true).whereType<File>())
      if (f.path.endsWith('_test.dart'))
        for (final RegExpMatch m in find.allMatches(f.readAsStringSync()))
          if (texts.any((String t) => _uses(t, m.group(1)!)))
            '${f.path}  "${m.group(1)}" is an app text — use strings.<key> (rule 3)',
  ];
}

bool _uses(String text, String typed) =>
    text == typed ||
    text.startsWith(typed) ||
    (typed.length >= 8 && text.contains(typed));
