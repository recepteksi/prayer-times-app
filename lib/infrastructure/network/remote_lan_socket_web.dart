/// No sockets in a browser: the web app never listens and always sends
/// through the site (`RemoteLanService` treats the throws as "not here").
final class RemoteLanSocket {
  RemoteLanSocket._();

  int get port => throw UnsupportedError(_none);

  static const String _none = 'no local network in a browser';

  static Future<RemoteLanSocket> bind(
    int port, {
    required String path,
    required int maxBytes,
    required Future<bool> Function(String body) onBody,
    required Future<void> Function(Future<void> Function() work) guard,
  }) async => throw UnsupportedError(_none);

  Future<void> close() async {}

  static Future<String> ip(bool Function(String ip) private) async =>
      throw UnsupportedError(_none);

  static Future<bool> post(String url, String json, Duration wait) async =>
      throw UnsupportedError(_none);
}
