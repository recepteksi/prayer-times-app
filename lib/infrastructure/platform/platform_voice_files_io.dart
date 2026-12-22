import 'dart:io';

import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/infrastructure/platform/voice_files_interface.dart';

/// The voice folders under `<filesDir>/quran_voices`; [open] answers null
/// without a folder (tests). A download that fails or comes up short is
/// deleted, never kept half.
final class PlatformVoiceFiles implements VoiceFilesInterface {
  PlatformVoiceFiles(this.root);

  static VoiceFilesInterface? open(String? filesDir) => filesDir == null
      ? null
      : PlatformVoiceFiles(Directory('$filesDir/quran_voices'));

  static const Duration _connect = Duration(seconds: 15);
  static const Duration _answer = Duration(seconds: 30);
  static const Duration _silence = Duration(seconds: 60);

  final Directory root;

  Directory _dir(String reciter) => Directory('${root.path}/$reciter');

  @override
  Map<String, int> list(String reciter) {
    final Directory d = _dir(reciter);
    if (!d.existsSync()) return <String, int>{};
    return <String, int>{
      for (final File f in d.listSync().whereType<File>())
        if (!f.path.endsWith('.part')) f.uri.pathSegments.last: f.lengthSync(),
    };
  }

  @override
  Set<String> reciters() => root.existsSync()
      ? {
          for (final d in root.listSync().whereType<Directory>())
            d.uri.pathSegments.where((s) => s.isNotEmpty).last,
        }
      : {};

  @override
  String path(String reciter, String name) => '${_dir(reciter).path}/$name';

  @override
  int bytes(String reciter) {
    final d = _dir(reciter);
    if (!d.existsSync()) return ValueConstants.zero;
    return d.listSync().whereType<File>().fold(
      ValueConstants.zero,
      (sum, f) => sum + f.lengthSync(),
    );
  }

  @override
  Future<void> download(
    Uri url,
    String reciter,
    String name, {
    int? expectedBytes,
    void Function(int received, int? total)? progress,
  }) async {
    final dir = _dir(reciter)..createSync(recursive: true);
    final part = File('${dir.path}/$name.part');
    final client = HttpClient()..connectionTimeout = _connect;
    try {
      final req = await client.getUrl(url);
      req.headers.set(HttpHeaders.userAgentHeader, 'PrayerTimesTV');
      final res = await req.close().timeout(_answer);
      if (res.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${res.statusCode}');
      }
      final total = res.contentLength > ValueConstants.zero
          ? res.contentLength
          : expectedBytes;
      final sink = part.openWrite();
      var got = ValueConstants.zero;
      try {
        await for (final chunk in res.timeout(_silence)) {
          sink.add(chunk);
          got += chunk.length;
          progress?.call(got, total);
        }
      } finally {
        await sink.close();
      }
      if (got == ValueConstants.zero || (total != null && got != total)) {
        throw HttpException('incomplete download ($got of $total bytes)');
      }
      if (expectedBytes != null && got != expectedBytes) {
        throw HttpException('size $got, expected $expectedBytes');
      }
      part.renameSync('${dir.path}/$name');
    } finally {
      client.close(force: true);
    }
  }

  @override
  void discard(String reciter, String name) {
    final File part = File('${_dir(reciter).path}/$name.part');
    if (part.existsSync()) part.deleteSync();
  }

  @override
  void delete(String reciter, String name) =>
      File(path(reciter, name)).deleteSync();

  @override
  void deleteAll(String reciter) {
    final d = _dir(reciter);
    if (d.existsSync()) d.deleteSync(recursive: true);
  }
}
