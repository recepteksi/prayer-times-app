import 'dart:convert';
import 'dart:math';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_repository.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_map_rules.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/platform/file_store_interface.dart';

/// `settings.json` in the app's private storage (browser storage on the web),
/// in the shape `SettingsMapRules` gives it (its keys are the ones every TV in
/// the field already has). The install id is made once ([_idBytes] random
/// bytes, hex) and kept.
@LazySingleton(as: SettingsRepositoryInterface)
class SettingsRepository extends BaseRepository
    implements SettingsRepositoryInterface {
  SettingsRepository(AppStorage storage) : _store = storage.files;

  static const String _name = 'settings.json';
  static const int _idBytes = 8;
  static const int _byteValues = 256;
  static const int _hex = 16;

  final FileStoreInterface? _store;
  BoardSettingsReadModel? _current;

  @override
  BoardSettingsReadModel read() {
    final BoardSettingsReadModel? cached = _current;
    if (cached != null) return cached;
    final Map<String, Object?> v = guardSyncOr(_saved, <String, Object?>{});
    final BoardSettingsReadModel settings = SettingsMapRules.fromMap(
      v,
      newId: _newId,
    );
    _current = settings;
    if (settings.installId != v['installId']) _save(settings);
    return settings;
  }

  @override
  void write(BoardSettingsReadModel settings) {
    if (settings == _current) return;
    _current = settings;
    _save(settings);
  }

  Map<String, Object?> _saved() => switch (_store?.read(_name)) {
    final String text =>
      (jsonDecode(text) as Map<Object?, Object?>).cast<String, Object?>(),
    null => <String, Object?>{},
  };

  void _save(BoardSettingsReadModel s) => guardSyncOr<void>(
    () => _store?.write(_name, jsonEncode(SettingsMapRules.toMap(s))),
    null,
  );

  static String _newId() {
    final Random r = Random.secure();
    return List<String>.generate(
      _idBytes,
      (_) => r
          .nextInt(_byteValues)
          .toRadixString(_hex)
          .padLeft(ValueConstants.two, '0'),
    ).join(CharConstants.empty);
  }
}
