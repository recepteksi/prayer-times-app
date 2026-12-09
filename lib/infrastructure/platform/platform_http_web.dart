import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Small GETs in the browser (it sets its own User-Agent). [getText] throws on
/// anything but HTTP 200. Browsers cannot read Diyanet directly (no CORS
/// headers), so [diyanetUrl] goes through the site's proxy
/// (site/api/diyanet.js).
abstract final class PlatformHttp {
  static const int _ok = 200;

  static Future<String> getText(
    String url, {
    required String userAgent,
    required Duration timeout,
  }) async {
    Future<String> get() async {
      final web.Response res = await web.window.fetch(url.toJS).toDart;
      if (res.status != _ok) throw StateError('HTTP ${res.status}');
      return (await res.text().toDart).toDart;
    }

    return get().timeout(timeout);
  }

  static String diyanetUrl(String host, String pathAndQuery) =>
      '/api/diyanet?p=${Uri.encodeQueryComponent(pathAndQuery)}';
}
