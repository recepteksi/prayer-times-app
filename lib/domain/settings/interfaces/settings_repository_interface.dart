import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';

/// The owner's choices, kept in a small file on the TV (browser storage on
/// the web). [read] never fails: unreadable storage gives the defaults, and a
/// missing install id is made and kept. [write] stores a new snapshot and
/// writes nothing when it equals the stored one; a failed write is ignored
/// (the board carries on with the choice in memory).
abstract interface class SettingsRepositoryInterface {
  BoardSettingsReadModel read();

  void write(BoardSettingsReadModel settings);
}
