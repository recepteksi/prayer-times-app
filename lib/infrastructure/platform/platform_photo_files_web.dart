import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:prayer_times_tv/infrastructure/platform/photo_files_interface.dart';
import 'package:web/web.dart' as web;

/// The browser's cache storage ([_cacheName]), so the photos stay between
/// visits and open without the internet; the names are read once, at [open].
/// A browser without it (or a page not on https) keeps them in memory for
/// the session.
final class PlatformPhotoFiles implements PhotoFilesInterface {
  PlatformPhotoFiles._(this._cache, this._names);

  static const String _cacheName = 'background-photos';
  static const String _folder = '/background-photos/';
  static const String _caches = 'caches';
  static const int _ok = 200;

  static Future<PhotoFilesInterface?> open(String? filesDir) async {
    if (!globalContext.has(_caches)) {
      return PlatformPhotoFiles._(null, <String>{});
    }
    final web.Cache cache = await web.window.caches.open(_cacheName).toDart;
    final JSArray<web.Request> kept = await cache.keys().toDart;
    return PlatformPhotoFiles._(cache, <String>{
      for (final web.Request r in kept.toDart)
        Uri.parse(r.url).pathSegments.last,
    });
  }

  final web.Cache? _cache;
  final Set<String> _names;
  final Map<String, Uint8List> _memory = <String, Uint8List>{};

  JSString _key(String name) => '$_folder$name'.toJS;

  Future<web.Response> _fetch(String url) async {
    final web.Response res = await web.window.fetch(url.toJS).toDart;
    if (res.status != _ok) throw StateError('HTTP ${res.status}');
    return res;
  }

  static Future<Uint8List> _bytes(web.Response res) async =>
      (await res.arrayBuffer().toDart).toDart.asUint8List();

  @override
  Future<Uint8List?> read(String name) async {
    final web.Cache? cache = _cache;
    if (cache == null || !_names.contains(name)) return _memory[name];
    final web.Response? res = await cache.match(_key(name)).toDart;
    return res == null ? null : _bytes(res);
  }

  @override
  Future<void> download(String url, String name) async {
    final Uint8List bytes = await _bytes(await _fetch(url));
    if (bytes.isEmpty) throw StateError('empty download');
    final web.Cache? cache = _cache;
    if (cache == null) {
      _memory[name] = bytes;
    } else {
      await cache.put(_key(name), web.Response(bytes.toJS)).toDart;
    }
    _names.add(name);
  }

  @override
  void delete(String name) {
    _names.remove(name);
    _memory.remove(name);
    _cache?.delete(_key(name));
  }

  @override
  Iterable<String> names() => _names.toList();
}
