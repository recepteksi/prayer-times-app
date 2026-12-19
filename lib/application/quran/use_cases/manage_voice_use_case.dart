import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/quran/enums/voice_action_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/voice_downloads_interface.dart';

/// Downloads, stops or deletes a reciter's files. A download starts at the
/// surah being read, so what is heard next is on the TV first.
@injectable
final class ManageVoiceUseCase {
  const ManageVoiceUseCase(this._quran);

  final QuranSessionInterface _quran;

  void call(VoiceActionEnum action, String reciterId) {
    if (!_quran.available) return;
    final VoiceDownloadsInterface voices = _quran.voices;
    switch (action) {
      case VoiceActionEnum.download:
        voices.download(
          reciterId,
          first: _quran.player.position.value?.surah ?? ValueConstants.one,
        );
      case VoiceActionEnum.stop:
        voices.stop();
      case VoiceActionEnum.delete:
        voices.delete(reciterId);
    }
  }
}
