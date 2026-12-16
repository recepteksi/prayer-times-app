import 'dart:io';

/// How large a screen file and a folder may grow: files under
/// `lib/presentation/` and Cubits at most [maxLines] lines, every folder in `lib/` at most
/// [maxFiles] files. Past that a file does more than one thing and a folder
/// hides what is in it: split by part or by purpose.
///
/// [knownDebt] lists what was larger when the rule came (2026-12-16) with its
/// size then. It only shrinks: an entry may not grow, and one that fits again is
/// reported until it is deleted.
List<String> sizeRules() => <String>[
  ..._files(),
  ..._folders(),
  for (final String path in knownDebt.keys)
    if (!File(path).existsSync() && !Directory(path).existsSync())
      '$path  gone — delete it from knownDebt',
];

const int maxLines = 300;
const int maxFiles = 15;

const Map<String, int> knownDebt = <String, int>{
  'lib/application/board/cubit/home/home_cubit.dart': 1022,
  'lib/infrastructure/platform': 19,
  'lib/presentation/base/ui/values/l10n': 17,
  'lib/presentation/board/pages/home/body/home_body.dart': 524,
  'lib/presentation/board/pages/home/widgets/menu/home_menu_items.dart': 326,
};

List<String> _files() => <String>[
  for (final File file in Directory(
    'lib',
  ).listSync(recursive: true).whereType<File>())
    if (_counted(file.path))
      ?_check(file.path, file.readAsLinesSync().length, maxLines, 'lines'),
];

bool _counted(String path) =>
    path.endsWith('.dart') &&
    !path.contains('/generated/') &&
    (path.startsWith('lib/presentation/') || path.endsWith('_cubit.dart'));

List<String> _folders() => <String>[
  for (final Directory folder in Directory(
    'lib',
  ).listSync(recursive: true).whereType<Directory>())
    ?_check(
      folder.path,
      folder
          .listSync()
          .whereType<File>()
          .where((File f) => f.path.endsWith('.dart'))
          .length,
      maxFiles,
      'files',
    ),
];

String? _check(String path, int size, int max, String unit) {
  final int? debt = knownDebt[path];
  if (debt != null && size <= max) {
    return '$path  fits now ($size $unit) — delete it from knownDebt';
  }
  return size > (debt ?? max)
      ? '$path  $size $unit, at most ${debt ?? max} — split it'
      : null;
}
