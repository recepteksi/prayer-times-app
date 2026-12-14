import 'package:prayer_times_tv/infrastructure/platform/file_store_interface.dart';
import 'package:prayer_times_tv/infrastructure/platform/photo_files_interface.dart';
import 'package:prayer_times_tv/infrastructure/platform/voice_files_interface.dart';

/// The TV's storage as the repositories see it: small text [files] (settings,
/// yearly tables), downloaded [voices] and background [photos]. Each is null
/// where there is none (tests; voices on the web).
final class AppStorage {
  const AppStorage({this.files, this.voices, this.photos});

  final FileStoreInterface? files;
  final VoiceFilesInterface? voices;
  final PhotoFilesInterface? photos;
}
