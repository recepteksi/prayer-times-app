import 'package:prayer_times_tv/domain/quran/read_models/voice_state_read_model.dart';
import 'package:quran_sync/quran_sync.dart';

/// Reciters' files downloaded to the device, one at a time.
///
/// [supported] is false on the web (it streams) and without storage.
/// [changes] fires whenever a download moves (at most once per MB) or ends;
/// [stateOf] is a reciter's state then. [download] fetches every missing file
/// of a reciter, the surah `first` first, and stops at the first failure
/// (no internet, full storage) — calling again continues; [stop] stops after
/// the file being downloaded. [localFile] is the downloaded copy of a clip.
abstract interface class VoiceDownloadsInterface {
  bool get supported;

  Stream<void> get changes;

  String? get downloadingId;

  VoiceStateReadModel stateOf(String reciterId);

  String? localFile(Reciter reciter, Clip clip);

  Future<void> download(String reciterId, {required int first});

  void stop();

  void delete(String reciterId);
}
