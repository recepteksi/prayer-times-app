import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';

/// Sound plays only while a Quran design is on screen. Opening the Quran
/// screen shows the text and waits for play; a reciter or reading just chosen
/// (`restart`) reads at once. Answers whether a reading was started, so the
/// caller can tick soon.
@injectable
final class SyncQuranUseCase {
  const SyncQuranUseCase(this._quran);

  final QuranSessionInterface _quran;

  Future<bool> call({required bool onScreen, required bool restart}) async {
    if (!_quran.available) return false;
    final bool active = _quran.player.isActive;
    if (onScreen && (restart || !active)) {
      await _quran.start(paused: !restart);
      return true;
    }
    if (!onScreen && active) await _quran.stop();
    return false;
  }
}
