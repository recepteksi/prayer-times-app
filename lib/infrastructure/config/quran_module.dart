import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_guard.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/quran/rules/quran_rules.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/quran/services/quran_session_service.dart';
import 'package:quran_meals/quran_meals.dart';
import 'package:quran_sync/quran_sync.dart';

/// The Quran session, loaded once before the app runs (text, reciters,
/// passages). A part that cannot load leaves the board working without it:
/// no text, no Quran screens; no bundled reciters, only quran.com's (each
/// surah's timings fetched when it is first read). The web always streams;
/// a TV streams only while online. The reciters' index (11 MB of word
/// timings) is parsed off the UI thread: on a slow TV it held the first
/// frame back for about half a second.
@module
abstract class QuranModule with BaseGuard {
  @preResolve
  @lazySingleton
  Future<QuranSessionInterface> quran(
    SettingsRepositoryInterface settings,
    AppStorage storage,
    DeviceInterface device,
  ) async => QuranSessionService(
    settings,
    await guardOr<QuranText?>(() => QuranText.load(meals: quranMeals), null),
    (await guardOr(
      _catalog,
      AudioCatalog.empty,
    )).withReciters(QuranCom.reciters(except: QuranRules.ownCopies)),
    storage.voices,
    () async => kIsWeb || await device.isOnline(),
  );

  static Future<AudioCatalog> _catalog() async => compute(
    _parse,
    await rootBundle.loadString('${QuranSessionService.audioDir}/index.json'),
  );

  static AudioCatalog _parse(String json) =>
      AudioCatalog.parse(QuranSessionService.audioDir, json);
}
