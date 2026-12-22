import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:ogg_opus_mp4/ogg_opus_mp4.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:web/web.dart' as web;

/// What the web version does instead of the Android side.
///
/// [checkUpdate] reads the site's update.json; a newer build reloads the page
/// (after [_reloadDelay]) and the fajr rule is returned as the Android updater
/// does. [loadFonts] fetches the Roboto weights the designs use (the browser
/// build has only the regular one). [canPlayOpus]: our own voice files are
/// Ogg Opus. [audioBlobUrl] holds a whole voice file in memory as a `blob:`
/// URL an `<audio>` plays and seeks exactly: Google Drive gives browsers no
/// CORS header and refuses `<audio src>`, so Drive files come through the
/// site's proxy `/api/voice` in [_part]-byte parts, [_parallel] at a time; the
/// last [_kept] files stay (a surah and its neighbours). Safari jumps to the
/// wrong second in an Ogg file (Hicr 36 played ayah 33, 2026-12-21), so for
/// Apple's engine (every iPhone and iPad browser) the same sound is
/// repackaged as MP4, whose table it follows exactly. [rest]: the page
/// lets go of its screen wake lock while the board rests, so the display may
/// sleep (`web/index.html`), and takes it again afterwards.
abstract final class BrowserBridge {
  static const int _ok = 200;
  static const int _part = 4000000;
  static const int _parallel = 4;
  static const int _kept = 3;
  static const String _appleVendor = 'Apple';
  static const Duration _reloadDelay = Duration(seconds: 3);
  static const Duration _updateTimeout = Duration(seconds: 20);
  static const Duration _fontTimeout = Duration(seconds: 15);
  static const Duration _partTimeout = Duration(minutes: 2);
  static const List<String> _weights = <String>[
    'Thin',
    'Light',
    'Regular',
    'Medium',
    'Bold',
  ];
  static final Map<String, String> _blobUrls = <String, String>{};

  static bool online() => web.window.navigator.onLine;

  static void rest({required bool on}) => _prayerRest(on.toJS);

  static Future<Map<String, String>> checkUpdate(int versionCode) async {
    final web.Response res = await web.window
        .fetch('/update.json?t=${DateTime.now().millisecondsSinceEpoch}'.toJS)
        .toDart
        .timeout(_updateTimeout);
    if (res.status != _ok) throw StateError('HTTP ${res.status}');
    final Map<String, Object?> m = (jsonDecode(
      (await res.text().toDart).toDart,
    ) as Map<Object?, Object?>).cast<String, Object?>();
    final bool newer =
        (m['versionCode'] as int? ?? ValueConstants.zero) > versionCode;
    if (newer) {
      Future<void>.delayed(_reloadDelay, () => web.window.location.reload());
    }
    return <String, String>{
      'result': newer ? 'installing' : 'none',
      'version': '${m['versionName'] ?? CharConstants.empty}',
      if (m['fajrRule'] case final String rule) 'fajrRule': rule,
    };
  }

  static bool fullScreen() => web.document.fullscreenElement != null;

  static void toggleFullScreen() {
    if (fullScreen()) {
      web.document.exitFullscreen();
    } else {
      web.document.documentElement?.requestFullscreen();
    }
  }

  static Future<void> loadFonts() async {
    final FontLoader loader = FontLoader('Roboto');
    for (final String weight in _weights) {
      loader.addFont(
        web.window
            .fetch('fonts/Roboto-$weight.ttf'.toJS)
            .toDart
            .then((web.Response r) => r.arrayBuffer().toDart)
            .then(
              (JSArrayBuffer b) => ByteData.sublistView(b.toDart.asUint8List()),
            ),
      );
    }
    await loader.load().timeout(_fontTimeout);
  }

  static bool canPlayOpus() =>
      (web.document.createElement('audio') as web.HTMLAudioElement)
          .canPlayType('audio/ogg; codecs=opus')
          .isNotEmpty;

  static bool _appleEngine() =>
      web.window.navigator.vendor.startsWith(_appleVendor);

  static Future<web.Blob> _asMp4(web.Blob ogg) async {
    final Uint8List bytes = (await ogg.arrayBuffer().toDart).toDart
        .asUint8List();
    return web.Blob(
      <JSUint8Array>[oggOpusToMp4(bytes).toJS].toJS,
      web.BlobPropertyBag(type: 'audio/mp4'),
    );
  }

  static Future<String> audioBlobUrl(String url, {int? bytes}) async {
    final String? hit = _blobUrls.remove(url);
    if (hit != null) return _blobUrls[url] = hit;
    final String? id = RegExp(
      r'drive\.usercontent\.google\.com/.*[?&]id=([\w-]+)',
    ).firstMatch(url)?.group(ValueConstants.one);
    final List<String> urls = id == null || bytes == null
        ? <String>[url]
        : <String>[
            for (int i = ValueConstants.zero; i * _part < bytes; i++)
              '/api/voice?id=$id&part=$i',
          ];
    Future<web.Blob> get(String u) async {
      final web.Response res = await web.window
          .fetch(u.toJS)
          .toDart
          .timeout(_partTimeout);
      if (res.status != _ok) throw StateError('HTTP ${res.status} for $u');
      return res.blob().toDart;
    }

    final List<web.Blob> parts = <web.Blob>[];
    for (int i = ValueConstants.zero; i < urls.length; i += _parallel) {
      parts.addAll(await Future.wait(urls.skip(i).take(_parallel).map(get)));
    }
    final bool mp3 = Uri.tryParse(url)?.path.endsWith('.mp3') ?? false;
    final web.Blob typed = web.Blob(
      parts.toJS,
      web.BlobPropertyBag(type: mp3 ? 'audio/mpeg' : 'audio/ogg'),
    );
    if (bytes != null && typed.size != bytes) {
      throw StateError('got ${typed.size} of $bytes bytes');
    }
    final String out = web.URL.createObjectURL(
      mp3 || !_appleEngine() ? typed : await _asMp4(typed),
    );
    _blobUrls[url] = out;
    while (_blobUrls.length > _kept) {
      web.URL.revokeObjectURL(_blobUrls.remove(_blobUrls.keys.first)!);
    }
    return out;
  }
}

@JS('prayerRest')
external void _prayerRest(JSBoolean on);
