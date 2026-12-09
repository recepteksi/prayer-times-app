import 'dart:convert';
import 'dart:io';

/// Small GETs outside the browser. [getText] throws on anything but HTTP 200
/// and follows redirects; [diyanetUrl] reaches Diyanet directly.
abstract final class PlatformHttp {
  static const Duration _connect = Duration(seconds: 10);

  static Future<String> getText(
    String url, {
    required String userAgent,
    required Duration timeout,
  }) async {
    final HttpClient client = HttpClient()..connectionTimeout = _connect;
    try {
      final HttpClientRequest req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, userAgent);
      final HttpClientResponse res = await req.close().timeout(timeout);
      if (res.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${res.statusCode}');
      }
      return await res.transform(utf8.decoder).join().timeout(timeout);
    } finally {
      client.close(force: true);
    }
  }

  static String diyanetUrl(String host, String pathAndQuery) =>
      '$host$pathAndQuery';
}
