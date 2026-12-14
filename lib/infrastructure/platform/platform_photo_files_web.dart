import 'dart:js_interop';
import 'dart:typed_data';

import 'package:prayer_times_tv/infrastructure/platform/photo_files_interface.dart';
import 'package:web/web.dart' as web;

/// The browser keeps the photos in memory for the session (its own HTTP
/// cache keeps them between visits; localStorage is too small for photos).
final class PlatformPhotoFiles implements PhotoFilesInterface {
  PlatformPhotoFiles._();

  static PhotoFilesInterface? open(String? filesDir) => PlatformPhotoFiles._();

  static const int _ok = 200;

  final Map<String, Uint8List> _files = <String, Uint8List>{};

  @override
  Uint8List? read(String name) => _files[name];

  @override
  Future<void> download(String url, String name) async {
    final web.Response res = await web.window.fetch(url.toJS).toDart;
    if (res.status != _ok) throw StateError('HTTP ${res.status}');
    final Uint8List bytes = (await res.arrayBuffer().toDart).toDart
        .asUint8List();
    if (bytes.isEmpty) throw StateError('empty download');
    _files[name] = bytes;
  }

  @override
  void delete(String name) => _files.remove(name);

  @override
  Iterable<String> names() => _files.keys.toList();

  @override
  void clear() => _files.clear();
}
