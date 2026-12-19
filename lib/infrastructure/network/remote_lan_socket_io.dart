import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:prayer_times_tv/core/constants/char_constants.dart';

/// The plain sockets behind `RemoteLanService` (they throw; the service
/// guards them). [bind] listens on every IPv4 address at `port` and answers
/// a POST to `path` with 202 when `onBody` takes its text, 400 otherwise;
/// a body over `maxBytes` is not read. `guard` wraps each request, so a
/// broken one never reaches the app. [ip] is the device's first private
/// IPv4 address (empty: none). [post] sends a JSON text and is true on 202.
final class RemoteLanSocket {
  RemoteLanSocket._(this._server);

  static const String _post = 'POST';
  static const int _none = 0;
  static const Duration _read = Duration(seconds: 5);

  final HttpServer _server;

  int get port => _server.port;

  static Future<RemoteLanSocket> bind(
    int port, {
    required String path,
    required int maxBytes,
    required Future<bool> Function(String body) onBody,
    required Future<void> Function(Future<void> Function() work) guard,
  }) async {
    final HttpServer server = await HttpServer.bind(
      InternetAddress.anyIPv4,
      port,
    );
    server.listen(
      (HttpRequest r) =>
          unawaited(guard(() => _serve(r, path, maxBytes, onBody))),
      onError: (Object _) {},
    );
    return RemoteLanSocket._(server);
  }

  static Future<void> _serve(
    HttpRequest r,
    String path,
    int maxBytes,
    Future<bool> Function(String body) onBody,
  ) async {
    final bool fits =
        r.method == _post &&
        r.uri.path == path &&
        r.contentLength > _none &&
        r.contentLength <= maxBytes;
    bool taken = false;
    if (fits) {
      final List<int> bytes = await r
          .fold<List<int>>(
            <int>[],
            (List<int> all, List<int> b) => all..addAll(b),
          )
          .timeout(_read);
      taken = bytes.length <= maxBytes && await onBody(utf8.decode(bytes));
    }
    r.response.statusCode = taken ? HttpStatus.accepted : HttpStatus.badRequest;
    await r.response.close();
  }

  Future<void> close() => _server.close(force: true);

  static Future<String> ip(bool Function(String ip) private) async {
    for (final NetworkInterface n in await NetworkInterface.list(
      type: InternetAddressType.IPv4,
    )) {
      for (final InternetAddress a in n.addresses) {
        if (!a.isLoopback && private(a.address)) return a.address;
      }
    }
    return CharConstants.empty;
  }

  static Future<bool> post(String url, String json, Duration wait) async {
    final HttpClient client = HttpClient()..connectionTimeout = wait;
    try {
      final HttpClientRequest req = await client.postUrl(Uri.parse(url));
      req.headers.contentType = ContentType.json;
      req.write(json);
      final HttpClientResponse res = await req.close().timeout(wait);
      await res.drain<void>();
      return res.statusCode == HttpStatus.accepted;
    } finally {
      client.close(force: true);
    }
  }
}
