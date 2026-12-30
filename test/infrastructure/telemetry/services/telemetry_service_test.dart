import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_channel.dart';
import 'package:prayer_times_tv/infrastructure/telemetry/services/telemetry_service.dart';

/// Notes the address asked for; the request itself fails like offline.
class _Offline extends HttpOverrides {
  final List<Uri> asked = <Uri>[];

  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client(asked);
}

class _Client implements HttpClient {
  _Client(this.asked);

  final List<Uri> asked;

  @override
  Future<HttpClientRequest> getUrl(Uri url) {
    asked.add(url);
    throw const SocketException('offline');
  }

  @override
  Object? noSuchMethod(Invocation i) => null;
}

void main() {
  final TestDefaultBinaryMessenger messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  tearDown(() {
    messenger.setMockMethodCallHandler(PlatformChannel.channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  Future<Map<String, String>> sent(
    TargetPlatform platform,
    Future<Object?> Function(MethodCall)? answer,
  ) async {
    debugDefaultTargetPlatformOverride = platform;
    messenger.setMockMethodCallHandler(PlatformChannel.channel, answer);
    final _Offline http = _Offline();
    await HttpOverrides.runWithHttpOverrides(
      () => TelemetryService().ping(
        firstOpen: false,
        installId: 'id',
        version: '1.0.0',
        place: '9545 Pendik',
        design: 'clock',
        colors: 'gold',
        font: 'roboto',
      ),
      http,
    );
    return http.asked.single.queryParameters;
  }

  test('a TV says why its screen went dark', () async {
    const Map<String, String> report = <String, String>{
      'model': 'PEAQ 32A7000',
      'sleep': '240',
      'off': '12-24 10:48/240/board',
    };
    final Map<String, String> q = await sent(
      TargetPlatform.android,
      (MethodCall c) async => c.method == 'screenReport' ? report : null,
    );
    expect(q, containsPair('install', 'id'));
    for (final MapEntry<String, String> e in report.entries) {
      expect(q, containsPair(e.key, e.value));
    }
  });

  test(
    'a Google Play copy, an old one and an iPhone send what they did',
    () async {
      for (final (
            TargetPlatform p,
            Future<Object?> Function(MethodCall)? answer,
          )
          in <(TargetPlatform, Future<Object?> Function(MethodCall)?)>[
            (TargetPlatform.android, (_) async => <String, String>{}),
            (TargetPlatform.android, null),
            (TargetPlatform.iOS, (_) async => <String, String>{'model': 'x'}),
          ]) {
        expect((await sent(p, answer)).keys.toSet(), <String>{
          'e',
          'install',
          'v',
          'place',
          'design',
          'colors',
          'font',
          'platform', //
        });
      }
    },
  );
}
