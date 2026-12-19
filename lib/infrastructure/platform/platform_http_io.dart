import 'dart:convert';
import 'dart:io';

/// Small GETs outside the browser. [getText] throws on anything but HTTP 200
/// and follows redirects; [postJson] sends a JSON body and gives the answer's
/// text (HTTP 200 only); [diyanetUrl] reaches Diyanet directly.
/// [serverDate] gives a server's `Date` header (a HEAD request). It accepts
/// any certificate: a wrong device clock makes every certificate look
/// expired, and that is exactly when the time is needed; only the header is
/// read, nothing is sent.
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

  static Future<String> postJson(
    String url,
    String json, {
    required String userAgent,
    required Duration timeout,
  }) async {
    final HttpClient client = HttpClient()..connectionTimeout = _connect;
    try {
      final HttpClientRequest req = await client.postUrl(Uri.parse(url));
      req.headers
        ..set(HttpHeaders.userAgentHeader, userAgent)
        ..contentType = ContentType.json;
      req.write(json);
      final HttpClientResponse res = await req.close().timeout(timeout);
      if (res.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${res.statusCode}');
      }
      return await res.transform(utf8.decoder).join().timeout(timeout);
    } finally {
      client.close(force: true);
    }
  }

  static Future<String> serverDate(
    String url, {
    required Duration timeout,
  }) async {
    final HttpClient client = HttpClient()
      ..connectionTimeout = timeout
      ..badCertificateCallback = (
        X509Certificate cert,
        String host,
        int port,
      ) => true;
    try {
      final HttpClientRequest req = await client
          .headUrl(Uri.parse(url))
          .timeout(timeout);
      final HttpClientResponse res = await req.close().timeout(timeout);
      await res.drain<void>();
      final String? date = res.headers.value(HttpHeaders.dateHeader);
      if (date == null) throw const HttpException('no Date header');
      return date;
    } finally {
      client.close(force: true);
    }
  }

  static String diyanetUrl(String host, String pathAndQuery) =>
      '$host$pathAndQuery';
}
