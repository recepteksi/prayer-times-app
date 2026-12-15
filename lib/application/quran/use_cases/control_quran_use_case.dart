import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_control_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_sync/quran_sync.dart';

/// Applies a [QuranControlEnum] to the reading. The volume moves in steps of
/// [volumeStep]. Answers false when nothing is being read (the key then does
/// what it does on the board).
@injectable
final class ControlQuranUseCase {
  const ControlQuranUseCase(this._quran);

  static const double volumeStep = .1;

  final QuranSessionInterface _quran;

  Future<bool> call(QuranControlEnum control) async {
    if (!_quran.available) return false;
    final QuranPlayer p = _quran.player;
    if (control == QuranControlEnum.pause) {
      p.pause();
      return true;
    }
    if (control == QuranControlEnum.resume) {
      p.resume();
      return true;
    }
    if (!p.isActive) return false;
    switch (control) {
      case QuranControlEnum.togglePause:
        p.togglePause();
      case QuranControlEnum.replayAyah:
        p.replayAyah();
      case QuranControlEnum.nextAyah:
        p.nextAyah();
      case QuranControlEnum.previousAyah:
        await _quran.previousAyah();
      case QuranControlEnum.volumeUp:
        p.setVolume(p.volume.value + volumeStep);
      case QuranControlEnum.volumeDown:
        p.setVolume(p.volume.value - volumeStep);
      case QuranControlEnum.restart:
        await _quran.restart();
      case QuranControlEnum.pause:
      case QuranControlEnum.resume:
        break;
    }
    return true;
  }
}
