import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/core/constants/failure_message_key.dart';
import 'package:prayer_times_tv/infrastructure/platform/voice_files_interface.dart';
import 'package:prayer_times_tv/infrastructure/quran/services/voice_download_service.dart';
import 'package:quran_sync/quran_sync.dart';

/// Voices on the device: download (resumable), failure reporting, delete,
/// and the player finding the downloaded copies.
void main() {
  AudioCatalog catalog() {
    Map<String, Object?> surah(int s) => {
      's': s,
      'from': 1,
      'to': 1,
      'file': null,
      'offset': 0,
      'basmalaEnd': null,
      'download': true,
      'url': 'https://audio.test/b/$s.opus',
      'bytes': 10,
      'ayahs': [
        [
          1,
          0,
          1000,
          [1, 0, 1000],
        ],
      ],
    };
    return AudioCatalog.parse(
      'assets/quran_audio',
      jsonEncode({
        'reciters': [
          {
            'id': 'a',
            'tr': 'A',
            'en': 'A',
            'clips': [
              {
                's': 1,
                'from': 1,
                'to': 1,
                'file': 'a/001.opus',
                'url': null,
                'offset': 0,
                'basmalaEnd': null,
                'ayahs': [
                  [
                    1,
                    0,
                    1000,
                    [1, 0, 1000],
                  ],
                ],
              },
            ],
          },
          {
            'id': 'b',
            'tr': 'B',
            'en': 'B',
            'clips': [for (var s = 1; s <= 5; s++) surah(s)],
          },
        ],
      }),
    );
  }

  test('file names: one plain file per surah, also for Drive links', () {
    Clip clip(String url) => Clip(
      surah: 2,
      from: 1,
      to: 286,
      file: null,
      url: url,
      offset: 0,
      basmalaEnd: null,
      ayahs: const [],
    );
    expect(
      VoiceDownloadService.fileName(
        clip(
          'https://drive.usercontent.google.com/download?id=1wIv5&export=download&confirm=t',
        ),
      ),
      '002.opus',
    );
    expect(
      VoiceDownloadService.fileName(
        clip('https://download.quranicaudio.com/qdc/x/murattal/2.mp3'),
      ),
      '002.mp3',
    );
    expect(
      VoiceDownloadService.fileName(clip('https://audio.test/b/2.opus?x=1')),
      '002.opus',
    );
  });

  test('a voice inside the app needs no download', () {
    final m = VoiceDownloadService(catalog(), _FakeFiles());
    expect(m.stateOf('a').bundled, isTrue);
    expect(m.stateOf('b').total, 5);
    expect(m.stateOf('b').onDevice, 0);
  });

  test(
    'a voice no longer offered is deleted from the device (Afâsî, 2026-12-05)',
    () async {
      final files = _FakeFiles();
      await files.download(
        Uri.parse('https://x/1.opus'),
        'alafasy',
        '001.opus',
      );
      await files.download(Uri.parse('https://x/1.opus'), 'b', '001.opus');
      VoiceDownloadService(catalog(), files);
      expect(files.reciters(), isNot(contains('alafasy')));
      expect(files.list('b').keys, {'001.opus'}, reason: 'offered voices stay');
    },
  );

  // 2026-12-23: corrected recordings came with new timings, but a TV that had
  // the old file kept playing it, so the highlight and the voice disagreed.
  test(
    'a downloaded recording that was corrected since is fetched again',
    () async {
      final files = _FakeFiles()
        ..keep('b', '001.opus', 10)
        ..keep('b', '002.opus', 9);
      final cat = catalog();
      final m = VoiceDownloadService(cat, files);
      final b = cat.reciter('b')!;
      expect(m.localFile(b, b.clipFor(const AyahRange(1, 1, 1))!), isNotNull);
      expect(m.localFile(b, b.clipFor(const AyahRange(2, 1, 1))!), isNull);
      expect(files.list('b').keys, {'001.opus'});
      await m.download('b', first: 1);
      expect(files.order.first, '002.opus');
      expect(m.stateOf('b').complete, isTrue);
    },
  );

  test('a voice deleted while it downloads shows no error', () async {
    final files = _FakeFiles()..failOn = '001.opus';
    final m = VoiceDownloadService(catalog(), files);
    files.during = () async => m.delete('b');
    await m.download('b', first: 1);
    expect(m.stateOf('b').error, isNull);
    expect(m.stateOf('b').onDevice, 0);
  });

  test('download fetches every surah once, from the one being read, and resumes after a failure', () async {
    final files = _FakeFiles()..failOn = '004.opus';
    final m = VoiceDownloadService(catalog(), files);
    await m.download('b', first: 3);
    expect(files.order, [
      '003.opus',
    ], reason: 'starts with the surah being read, stops at the failure');
    expect(m.stateOf('b').error, FailureMessageKey.network);
    expect(m.stateOf('b').onDevice, 1);
    expect(m.downloadingId, isNull);

    files.failOn = null;
    await m.download('b', first: 3);
    expect(files.order, [
      '003.opus',
      '004.opus',
      '005.opus',
      '001.opus',
      '002.opus',
    ], reason: 'nothing twice');
    expect(m.stateOf('b').complete, isTrue);
    expect(m.stateOf('b').error, isNull);
    expect(m.stateOf('b').bytes, 50);
  });

  test('the player plays downloaded copies; delete frees them', () async {
    final files = _FakeFiles();
    final cat = catalog();
    final m = VoiceDownloadService(cat, files);
    final b = cat.reciter('b')!;
    final clip = b.clipFor(const AyahRange(2, 1, 1))!;
    expect(m.localFile(b, clip), isNull);
    await m.download('b', first: 1);
    expect(m.localFile(b, clip), '/voices/b/002.opus');
    m.delete('b');
    expect(m.localFile(b, clip), isNull);
    expect(m.stateOf('b').onDevice, 0);
    expect(m.stateOf('b').bytes, 0);
    expect(files.list('b'), isEmpty);
  });

  test('on the web nothing is downloaded (the browser streams)', () async {
    final m = VoiceDownloadService(catalog(), null);
    expect(m.supported, isFalse);
    await m.download('b', first: 1);
    expect(m.stateOf('b').onDevice, 0);
  });
}

class _FakeFiles implements VoiceFilesInterface {
  final _files = <String, Map<String, int>>{};
  final order = <String>[];
  String? failOn;
  final discarded = <String>[];
  Future<void> Function()? during;

  void keep(String reciter, String name, int bytes) =>
      (_files[reciter] ??= {})[name] = bytes;

  @override
  Map<String, int> list(String reciter) => {...?_files[reciter]};
  @override
  void delete(String reciter, String name) => _files[reciter]?.remove(name);
  @override
  Set<String> reciters() => _files.keys.toSet();
  @override
  String path(String reciter, String name) => '/voices/$reciter/$name';
  @override
  int bytes(String reciter) =>
      _files[reciter]?.values.fold<int>(0, (a, b) => a + b) ?? 0;
  @override
  Future<void> download(
    Uri url,
    String reciter,
    String name, {
    int? expectedBytes,
    void Function(int, int?)? progress,
  }) async {
    await during?.call();
    if (name == failOn) throw StateError('no internet');
    order.add(name);
    progress?.call(10, 10);
    (_files[reciter] ??= {})[name] = 10;
  }

  @override
  void discard(String reciter, String name) => discarded.add(name);

  @override
  void deleteAll(String reciter) => _files.remove(reciter);
}
