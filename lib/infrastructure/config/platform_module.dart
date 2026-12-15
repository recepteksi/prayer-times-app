import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_guard.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/platform/photo_files_interface.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_channel.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_file_store.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_photo_files.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_voice_files.dart';

/// Registrations that are values rather than classes: the method channel, and
/// the storage, opened once before the app runs. Android names its private
/// folder over the channel; elsewhere there is none (the web keeps its files
/// in the browser). Storage that cannot be opened (a browser that blocks
/// it) leaves the board working on its bundled data.
@module
abstract class PlatformModule with BaseGuard {
  MethodChannel get channel => PlatformChannel.channel;

  @preResolve
  @lazySingleton
  Future<AppStorage> storage(MethodChannel channel) async {
    final String? dir = kIsWeb
        ? null
        : await guardOr(() => channel.invokeMethod<String>('filesDir'), null);
    return AppStorage(
      files: guardSyncOr(() => PlatformFileStore.open(dir), null),
      voices: PlatformVoiceFiles.open(dir),
      photos: await guardOr<PhotoFilesInterface?>(
        () => PlatformPhotoFiles.open(dir),
        null,
      ),
    );
  }
}
