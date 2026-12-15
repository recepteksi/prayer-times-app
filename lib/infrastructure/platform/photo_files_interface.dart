import 'dart:typed_data';

/// Background photos and their previews on the device: files in
/// `<filesDir>/backgrounds` (on the web, in the browser's cache
/// storage, so they stay between visits).
///
/// [read] gives a file's bytes, null when it is not there; [download]
/// fetches a URL to a temporary file and renames it only when complete,
/// throwing on any failure; [delete] removes one file, [names] lists them.
abstract interface class PhotoFilesInterface {
  Future<Uint8List?> read(String name);

  Future<void> download(String url, String name);

  void delete(String name);

  Iterable<String> names();
}
