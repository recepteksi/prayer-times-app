import 'dart:io';

/// How large a file and a folder may grow (the limits of the sister project
/// Recipely, owner 2026-12-19): every file in `lib/` at most [maxLines]
/// lines, a use case at most [maxUseCaseLines], an entity or value object at
/// most [maxEntityLines]; every folder in `lib/` at most [maxFiles] files.
/// Past that a file does more than one thing and a folder hides what is in it:
/// split by part or by purpose (a Cubit into `parts/`, see rule 5).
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
const int maxUseCaseLines = 120;
const int maxEntityLines = 80;
const int maxFiles = 15;

const Map<String, int> knownDebt = <String, int>{
  'lib/infrastructure/platform': 19,
  'lib/presentation/base/ui/values/l10n': 17,
};

List<String> _files() => <String>[
  for (final File file in Directory(
    'lib',
  ).listSync(recursive: true).whereType<File>())
    if (_counted(file.path))
      ?_check(
        file.path,
        file.readAsLinesSync().length,
        _limit(file.path),
        'lines',
      ),
];

bool _counted(String path) =>
    path.endsWith('.dart') &&
    !path.contains('/generated/') &&
    !path.endsWith('.config.dart');

int _limit(String path) => path.endsWith('_use_case.dart')
    ? maxUseCaseLines
    : path.endsWith('_entity.dart') || path.endsWith('_value_object.dart')
    ? maxEntityLines
    : maxLines;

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
