@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/infrastructure/platform/browser_bridge_web.dart';
import 'package:web/web.dart' as web;

/// A tenth of a second of Ogg Opus.
const String _tone =
    'T2dnUwACAAAAAAAAAAAAAAAAAAAAAAIotXIBE09wdXNIZWFkAQE4AYC7AAAAAABP'
    'Z2dTAAAAAAAAAAAAAAAAAAABAAAASZW+VAEuT3B1c1RhZ3MGAAAAZmZtcGVnAQAA'
    'ABQAAABlbmNvZGVyPUxhdmMgbGlib3B1c09nZ1MABPgTAAAAAAAAAAAAAAIAAAAS'
    'YMjZBg0WDw8PEAiDbYLQHP3qSf4BP8AIpxqlq/ryRdNu5zt1esUQ7swv0LzgCKEv'
    'EOSEYb9hM1x9hGx8CKE40HcyqlxL7V1flQrwCKE40Hcyql5SjyBgjm+QCAY6fkI3'
    'rwSqW4vuP/GFhg==';

void _vendor(String name) {
  final JSObject described = JSObject()
    ..['value'] = name.toJS
    ..['configurable'] = true.toJS;
  (globalContext['Object']! as JSObject).callMethod<JSAny?>(
    'defineProperty'.toJS,
    web.window.navigator,
    'vendor'.toJS,
    described,
  );
}

Future<String> _typeOf(String file) async {
  final String url = await BrowserBridge.audioBlobUrl(
    'data:audio/ogg;base64,$_tone#$file',
  );
  final web.Response got = await web.window.fetch(url.toJS).toDart;
  return (await got.blob().toDart).type;
}

/// Runs in a browser only: `flutter test --platform chrome`, with this file.
void main() {
  /// Video of 2026-12-21, an iPad: Hicr 36 was on the screen while ayah 33 was
  /// heard. WebKit guesses positions in an Ogg file; an MP4 has a table.
  test(
    'on an iPad the voice is an MP4, so ayahs start where they should',
    () async {
      _vendor('Apple Computer, Inc.');
      expect(await _typeOf('ipad'), 'audio/mp4');
    },
  );

  test('other browsers keep the Ogg file', () async {
    _vendor('Google Inc.');
    expect(await _typeOf('chrome'), 'audio/ogg');
  });
}
