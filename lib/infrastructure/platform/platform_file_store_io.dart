import 'dart:io';

import 'package:prayer_times_tv/infrastructure/platform/file_store_interface.dart';

/// The files of the folder [path]. [open] answers null without a folder
/// (tests). A write goes to a temporary file that is then renamed, so a power
/// cut never leaves half a file.
final class PlatformFileStore implements FileStoreInterface {
  PlatformFileStore(this.path);

  final String path;

  static FileStoreInterface? open(String? filesDir) =>
      filesDir == null ? null : PlatformFileStore(filesDir);

  File _file(String name) => File('$path/$name');

  @override
  Iterable<String> names() {
    final Directory dir = Directory(path);
    if (!dir.existsSync()) return const <String>[];
    return dir.listSync().whereType<File>().map(
      (File f) => f.uri.pathSegments.last,
    );
  }

  @override
  String? read(String name) {
    final File f = _file(name);
    return f.existsSync() ? f.readAsStringSync() : null;
  }

  @override
  void write(String name, String text) {
    final File f = _file(name);
    File('${f.path}.tmp')
      ..writeAsStringSync(text, flush: true)
      ..renameSync(f.path);
  }

  @override
  void delete(String name) => _file(name).deleteSync();

  @override
  DateTime modified(String name) => _file(name).lastModifiedSync();
}
