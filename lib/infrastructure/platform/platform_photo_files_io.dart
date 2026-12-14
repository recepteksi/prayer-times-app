import 'dart:io';
import 'dart:typed_data';

import 'package:prayer_times_tv/infrastructure/platform/photo_files_interface.dart';

/// The `<filesDir>/backgrounds` folder; [open] answers null without a folder
/// (tests). A download that fails or comes up short is deleted, never kept
/// half.
final class PlatformPhotoFiles implements PhotoFilesInterface {
  PlatformPhotoFiles(this.root);

  static PhotoFilesInterface? open(String? filesDir) => filesDir == null
      ? null
      : PlatformPhotoFiles(Directory('$filesDir/backgrounds'));

  static const Duration _connect = Duration(seconds: 15);
  static const Duration _answer = Duration(seconds: 30);
  static const Duration _silence = Duration(seconds: 60);
  static const String _part = '.part';
  static const String _agent = 'PrayerTimes';

  final Directory root;

  File _file(String name) => File('${root.path}/$name');

  @override
  Uint8List? read(String name) {
    final File f = _file(name);
    return f.existsSync() ? f.readAsBytesSync() : null;
  }

  @override
  Future<void> download(String url, String name) async {
    root.createSync(recursive: true);
    final File part = _file('$name$_part');
    final HttpClient client = HttpClient()..connectionTimeout = _connect;
    try {
      final HttpClientRequest req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, _agent);
      final HttpClientResponse res = await req.close().timeout(_answer);
      if (res.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${res.statusCode}');
      }
      final IOSink sink = part.openWrite();
      int got = 0;
      try {
        await for (final List<int> chunk in res.timeout(_silence)) {
          sink.add(chunk);
          got += chunk.length;
        }
      } finally {
        await sink.close();
      }
      if (got == 0 || (res.contentLength > 0 && got != res.contentLength)) {
        throw HttpException('incomplete download ($got bytes)');
      }
      part.renameSync(_file(name).path);
    } finally {
      client.close(force: true);
      if (part.existsSync()) part.deleteSync();
    }
  }

  @override
  void delete(String name) {
    final File f = _file(name);
    if (f.existsSync()) f.deleteSync();
  }

  @override
  Iterable<String> names() => root.existsSync()
      ? <String>[
          for (final File f in root.listSync().whereType<File>())
            if (!f.path.endsWith(_part)) f.uri.pathSegments.last,
        ]
      : const <String>[];

  @override
  void clear() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  }
}
