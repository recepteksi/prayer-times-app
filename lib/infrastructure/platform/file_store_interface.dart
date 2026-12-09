/// A few small named text files: the app's private folder on Android, the
/// browser's localStorage in the web version. Everything is synchronous and
/// tiny (settings, one or two yearly tables). [write] replaces a file and
/// never leaves half of one; [modified] is its last write.
abstract interface class FileStoreInterface {
  Iterable<String> names();

  String? read(String name);

  void write(String name, String text);

  void delete(String name);

  DateTime modified(String name);
}
