import 'package:prayer_times_tv/infrastructure/platform/file_store_interface.dart';
import 'package:prayer_times_tv/infrastructure/platform/voice_files_interface.dart';

/// The TV's storage as the repositories see it: small text [files] (settings,
/// yearly tables) and downloaded [voices]. Either is null where there is none
/// (tests; voices on the web).
final class AppStorage {
  const AppStorage({this.files, this.voices});

  final FileStoreInterface? files;
  final VoiceFilesInterface? voices;
}
