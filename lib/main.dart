import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/device/use_cases/read_device_status_use_case.dart';
import 'package:prayer_times_tv/application/device/use_cases/send_device_texts_use_case.dart';
import 'package:prayer_times_tv/application/di/injection.dart';
import 'package:prayer_times_tv/application/settings/use_cases/read_settings_use_case.dart';
import 'package:prayer_times_tv/application/times/use_cases/load_times_use_case.dart';
import 'package:prayer_times_tv/domain/board/rules/board_clock_rules.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/android_texts.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/use_board_language.dart';
import 'package:prayer_times_tv/presentation/prayer_times_app.dart';
import 'package:quran_sync/quran_sync.dart' show initQuranSync;

/// Composition root: registers everything, loads the place's times and the
/// day's texts (with the Quran, in parallel), sets the colours and the
/// language, gives the Android side its texts and shows the board (full
/// screen on a TV, between the system bars on a phone or tablet). A low-memory
/// device (a 1 GB TV) keeps a small image cache: the decoded background photo
/// (~8 MB at 1080p) and the picker's previews, not Flutter's default 100 MB.
const int _lowRamImageBytes = 24 << 20;

const int _lowRamImages = 40;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initQuranSync();
  await configureDependencies();
  final DeviceStatusReadModel device = await getIt<ReadDeviceStatusUseCase>()();
  final bool tv = kIsWeb || device.tv;
  if (device.lowRam) {
    PaintingBinding.instance.imageCache
      ..maximumSizeBytes = _lowRamImageBytes
      ..maximumSize = _lowRamImages;
  }
  SystemChrome.setEnabledSystemUIMode(
    tv ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
  );
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  final BoardSettingsReadModel settings = getIt<ReadSettingsUseCase>()();
  AppPalette.apply(settings.colors);
  await Future.wait(<Future<void>>[
    getIt<LoadTimesUseCase>()(now: BoardClockRules.turkey(DateTime.now())),
    if (kIsWeb) getIt<DeviceInterface>().loadFonts(),
  ]);
  useBoardLanguage(settings.language);
  getIt<SendDeviceTextsUseCase>()(androidTexts());
  runApp(PrayerTimesApp(language: settings.language));
}
