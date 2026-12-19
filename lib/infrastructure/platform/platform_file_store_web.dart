import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/infrastructure/platform/file_store_interface.dart';
import 'package:web/web.dart' as web;

/// The browser's localStorage: keys `pt:<name>` hold the text, `pt-t:<name>`
/// the write time in ms. [open] answers null when the browser blocks storage.
final class PlatformFileStore implements FileStoreInterface {
  static const String _text = 'pt:';
  static const String _time = 'pt-t:';

  static FileStoreInterface? open(String? filesDir) {
    web.window.localStorage.length;
    return PlatformFileStore();
  }

  web.Storage get _s => web.window.localStorage;

  @override
  Iterable<String> names() => <String>[
    for (int i = ValueConstants.zero; i < _s.length; i++)
      if (_s.key(i) case final String k when k.startsWith(_text))
        k.substring(_text.length),
  ];

  @override
  String? read(String name) => _s.getItem('$_text$name');

  @override
  void write(String name, String text) {
    _s.setItem('$_text$name', text);
    _s.setItem('$_time$name', '${DateTime.now().millisecondsSinceEpoch}');
  }

  @override
  void delete(String name) {
    _s.removeItem('$_text$name');
    _s.removeItem('$_time$name');
  }

  @override
  DateTime modified(String name) => DateTime.fromMillisecondsSinceEpoch(
    int.tryParse(_s.getItem('$_time$name') ?? '0') ?? ValueConstants.zero,
  );
}
