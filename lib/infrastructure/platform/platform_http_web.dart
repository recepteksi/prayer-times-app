import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Small GETs in the browser (it sets its own User-Agent). [getText] throws on
/// anything but HTTP 200. Browsers cannot read Diyanet directly (no CORS
/// headers), so [diyanetUrl] goes through the site's proxy
/// (site/api/diyanet.js). [serverDate] gives our own site's `Date` header (a
/// HEAD request, never from the browser cache).
abstract final class PlatformHttp {
  static const int _ok = 200;
  static const String _head = 'HEAD';
  static const String _noStore = 'no-store';
  static const String _dateHeader = 'date';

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

  static Future<String> serverDate(
    String url, {
    required Duration timeout,
  }) async {
    Future<String> head() async {
      final web.Response res = await web.window
          .fetch(url.toJS, web.RequestInit(method: _head, cache: _noStore))
          .toDart;
      final String? date = res.headers.get(_dateHeader);
      if (date == null) throw StateError('no Date header');
      return date;
    }

    return head().timeout(timeout);
  }

  static String diyanetUrl(String host, String pathAndQuery) =>
      '/api/diyanet?p=${Uri.encodeQueryComponent(pathAndQuery)}';
}
