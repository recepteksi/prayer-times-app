import 'package:prayer_times_tv/infrastructure/platform/voice_files_interface.dart';

/// The browser keeps no voice files: it streams them.
abstract final class PlatformVoiceFiles {
  static VoiceFilesInterface? open(String? filesDir) => null;
}
