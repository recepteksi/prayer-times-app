// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:flutter/services.dart' as _i281;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:prayer_times_tv/application/announcement/use_cases/link_phones_use_case.dart'
    as _i687;
import 'package:prayer_times_tv/application/announcement/use_cases/save_announcement_use_case.dart'
    as _i62;
import 'package:prayer_times_tv/application/announcement/use_cases/sync_announcement_use_case.dart'
    as _i742;
import 'package:prayer_times_tv/application/background/use_cases/choose_background_use_case.dart'
    as _i689;
import 'package:prayer_times_tv/application/background/use_cases/clear_backgrounds_use_case.dart'
    as _i648;
import 'package:prayer_times_tv/application/background/use_cases/download_backgrounds_use_case.dart'
    as _i410;
import 'package:prayer_times_tv/application/background/use_cases/list_backgrounds_use_case.dart'
    as _i423;
import 'package:prayer_times_tv/application/background/use_cases/load_background_preview_use_case.dart'
    as _i192;
import 'package:prayer_times_tv/application/background/use_cases/read_background_use_case.dart'
    as _i911;
import 'package:prayer_times_tv/application/background/use_cases/update_backgrounds_use_case.dart'
    as _i343;
import 'package:prayer_times_tv/application/board/cubit/announcement/announcement_cubit.dart'
    as _i0;
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart'
    as _i645;
import 'package:prayer_times_tv/application/board/use_cases/read_board_use_case.dart'
    as _i141;
import 'package:prayer_times_tv/application/board/use_cases/read_network_time_use_case.dart'
    as _i303;
import 'package:prayer_times_tv/application/daily/use_cases/get_daily_entry_use_case.dart'
    as _i652;
import 'package:prayer_times_tv/application/device/use_cases/check_online_use_case.dart'
    as _i352;
import 'package:prayer_times_tv/application/device/use_cases/read_device_status_use_case.dart'
    as _i54;
import 'package:prayer_times_tv/application/device/use_cases/run_device_action_use_case.dart'
    as _i868;
import 'package:prayer_times_tv/application/device/use_cases/send_device_texts_use_case.dart'
    as _i763;
import 'package:prayer_times_tv/application/place/use_cases/change_place_use_case.dart'
    as _i478;
import 'package:prayer_times_tv/application/place/use_cases/list_districts_use_case.dart'
    as _i497;
import 'package:prayer_times_tv/application/place/use_cases/list_provinces_use_case.dart'
    as _i271;
import 'package:prayer_times_tv/application/place/use_cases/locate_place_use_case.dart'
    as _i362;
import 'package:prayer_times_tv/application/quran/use_cases/choose_reading_use_case.dart'
    as _i677;
import 'package:prayer_times_tv/application/quran/use_cases/choose_reciter_use_case.dart'
    as _i1061;
import 'package:prayer_times_tv/application/quran/use_cases/control_quran_use_case.dart'
    as _i520;
import 'package:prayer_times_tv/application/quran/use_cases/cycle_quran_option_use_case.dart'
    as _i491;
import 'package:prayer_times_tv/application/quran/use_cases/manage_voice_use_case.dart'
    as _i853;
import 'package:prayer_times_tv/application/quran/use_cases/sync_quran_use_case.dart'
    as _i992;
import 'package:prayer_times_tv/application/settings/use_cases/read_settings_use_case.dart'
    as _i804;
import 'package:prayer_times_tv/application/settings/use_cases/save_settings_use_case.dart'
    as _i994;
import 'package:prayer_times_tv/application/telemetry/use_cases/send_ping_use_case.dart'
    as _i454;
import 'package:prayer_times_tv/application/times/use_cases/load_times_use_case.dart'
    as _i1001;
import 'package:prayer_times_tv/application/times/use_cases/sync_times_use_case.dart'
    as _i697;
import 'package:prayer_times_tv/application/update/use_cases/check_app_update_use_case.dart'
    as _i982;
import 'package:prayer_times_tv/application/update/use_cases/open_store_update_use_case.dart'
    as _i938;
import 'package:prayer_times_tv/domain/announcement/interfaces/announcement_remote_interface.dart'
    as _i801;
import 'package:prayer_times_tv/domain/background/interfaces/background_repository_interface.dart'
    as _i460;
import 'package:prayer_times_tv/domain/board/interfaces/network_time_interface.dart'
    as _i952;
import 'package:prayer_times_tv/domain/daily/interfaces/daily_repository_interface.dart'
    as _i253;
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart'
    as _i378;
import 'package:prayer_times_tv/domain/place/interfaces/places_repository_interface.dart'
    as _i395;
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart'
    as _i380;
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart'
    as _i360;
import 'package:prayer_times_tv/domain/telemetry/interfaces/telemetry_interface.dart'
    as _i123;
import 'package:prayer_times_tv/domain/times/interfaces/times_repository_interface.dart'
    as _i494;
import 'package:prayer_times_tv/domain/update/interfaces/update_interface.dart'
    as _i805;
import 'package:prayer_times_tv/infrastructure/announcement/services/announcement_remote_service.dart'
    as _i933;
import 'package:prayer_times_tv/infrastructure/background/repositories/background_repository.dart'
    as _i873;
import 'package:prayer_times_tv/infrastructure/board/services/network_time_service.dart'
    as _i967;
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart'
    as _i907;
import 'package:prayer_times_tv/infrastructure/config/platform_module.dart'
    as _i136;
import 'package:prayer_times_tv/infrastructure/config/quran_module.dart'
    as _i198;
import 'package:prayer_times_tv/infrastructure/daily/repositories/daily_repository.dart'
    as _i527;
import 'package:prayer_times_tv/infrastructure/device/services/device_service.dart'
    as _i71;
import 'package:prayer_times_tv/infrastructure/network/diyanet_client.dart'
    as _i858;
import 'package:prayer_times_tv/infrastructure/place/repositories/places_repository.dart'
    as _i936;
import 'package:prayer_times_tv/infrastructure/settings/repositories/settings_repository.dart'
    as _i448;
import 'package:prayer_times_tv/infrastructure/telemetry/services/telemetry_service.dart'
    as _i94;
import 'package:prayer_times_tv/infrastructure/times/repositories/times_repository.dart'
    as _i127;
import 'package:prayer_times_tv/infrastructure/update/services/app_store_lookup_service.dart'
    as _i620;
import 'package:prayer_times_tv/infrastructure/update/services/update_service.dart'
    as _i970;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final platformModule = _$PlatformModule();
    final quranModule = _$QuranModule();
    gh.factory<_i281.MethodChannel>(() => platformModule.channel);
    gh.lazySingleton<_i858.DiyanetClient>(() => _i858.DiyanetClient());
    gh.lazySingleton<_i620.AppStoreLookupService>(
      () => const _i620.AppStoreLookupService(),
    );
    gh.lazySingleton<_i395.PlacesRepositoryInterface>(
      () => _i936.PlacesRepository(gh<_i858.DiyanetClient>()),
    );
    await gh.lazySingletonAsync<_i907.AppStorage>(
      () => platformModule.storage(gh<_i281.MethodChannel>()),
      preResolve: true,
    );
    gh.lazySingleton<_i253.DailyRepositoryInterface>(
      () => _i527.DailyRepository(),
    );
    gh.lazySingleton<_i801.AnnouncementRemoteInterface>(
      () => _i933.AnnouncementRemoteService(),
    );
    gh.lazySingleton<_i378.DeviceInterface>(
      () => _i71.DeviceService(gh<_i281.MethodChannel>()),
    );
    gh.lazySingleton<_i123.TelemetryInterface>(() => _i94.TelemetryService());
    gh.lazySingleton<_i952.NetworkTimeInterface>(
      () => _i967.NetworkTimeService(),
    );
    gh.factory<_i497.ListDistrictsUseCase>(
      () => _i497.ListDistrictsUseCase(gh<_i395.PlacesRepositoryInterface>()),
    );
    gh.factory<_i271.ListProvincesUseCase>(
      () => _i271.ListProvincesUseCase(gh<_i395.PlacesRepositoryInterface>()),
    );
    gh.factory<_i352.CheckOnlineUseCase>(
      () => _i352.CheckOnlineUseCase(gh<_i378.DeviceInterface>()),
    );
    gh.factory<_i54.ReadDeviceStatusUseCase>(
      () => _i54.ReadDeviceStatusUseCase(gh<_i378.DeviceInterface>()),
    );
    gh.factory<_i868.RunDeviceActionUseCase>(
      () => _i868.RunDeviceActionUseCase(gh<_i378.DeviceInterface>()),
    );
    gh.factory<_i763.SendDeviceTextsUseCase>(
      () => _i763.SendDeviceTextsUseCase(gh<_i378.DeviceInterface>()),
    );
    gh.factory<_i362.LocatePlaceUseCase>(
      () => _i362.LocatePlaceUseCase(
        gh<_i378.DeviceInterface>(),
        gh<_i395.PlacesRepositoryInterface>(),
      ),
    );
    gh.lazySingleton<_i494.TimesRepositoryInterface>(
      () => _i127.TimesRepository(
        gh<_i907.AppStorage>(),
        gh<_i858.DiyanetClient>(),
      ),
    );
    gh.lazySingleton<_i460.BackgroundRepositoryInterface>(
      () => _i873.BackgroundRepository(gh<_i907.AppStorage>()),
    );
    gh.factory<_i697.SyncTimesUseCase>(
      () => _i697.SyncTimesUseCase(gh<_i494.TimesRepositoryInterface>()),
    );
    gh.lazySingleton<_i805.UpdateInterface>(
      () => _i970.UpdateService(
        gh<_i281.MethodChannel>(),
        gh<_i620.AppStoreLookupService>(),
      ),
    );
    gh.lazySingleton<_i360.SettingsRepositoryInterface>(
      () => _i448.SettingsRepository(gh<_i907.AppStorage>()),
    );
    gh.factory<_i141.ReadBoardUseCase>(
      () => _i141.ReadBoardUseCase(
        gh<_i494.TimesRepositoryInterface>(),
        gh<_i360.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i478.ChangePlaceUseCase>(
      () => _i478.ChangePlaceUseCase(
        gh<_i494.TimesRepositoryInterface>(),
        gh<_i360.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i982.CheckAppUpdateUseCase>(
      () => _i982.CheckAppUpdateUseCase(
        gh<_i805.UpdateInterface>(),
        gh<_i360.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i689.ChooseBackgroundUseCase>(
      () => _i689.ChooseBackgroundUseCase(
        gh<_i460.BackgroundRepositoryInterface>(),
        gh<_i360.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i648.ClearBackgroundsUseCase>(
      () => _i648.ClearBackgroundsUseCase(
        gh<_i460.BackgroundRepositoryInterface>(),
        gh<_i360.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i911.ReadBackgroundUseCase>(
      () => _i911.ReadBackgroundUseCase(
        gh<_i460.BackgroundRepositoryInterface>(),
        gh<_i360.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i343.UpdateBackgroundsUseCase>(
      () => _i343.UpdateBackgroundsUseCase(
        gh<_i460.BackgroundRepositoryInterface>(),
        gh<_i360.SettingsRepositoryInterface>(),
      ),
    );
    await gh.lazySingletonAsync<_i380.QuranSessionInterface>(
      () => quranModule.quran(
        gh<_i360.SettingsRepositoryInterface>(),
        gh<_i907.AppStorage>(),
        gh<_i378.DeviceInterface>(),
      ),
      preResolve: true,
    );
    gh.factory<_i410.DownloadBackgroundsUseCase>(
      () => _i410.DownloadBackgroundsUseCase(
        gh<_i460.BackgroundRepositoryInterface>(),
      ),
    );
    gh.factory<_i423.ListBackgroundsUseCase>(
      () => _i423.ListBackgroundsUseCase(
        gh<_i460.BackgroundRepositoryInterface>(),
      ),
    );
    gh.factory<_i192.LoadBackgroundPreviewUseCase>(
      () => _i192.LoadBackgroundPreviewUseCase(
        gh<_i460.BackgroundRepositoryInterface>(),
      ),
    );
    gh.factory<_i303.ReadNetworkTimeUseCase>(
      () => _i303.ReadNetworkTimeUseCase(gh<_i952.NetworkTimeInterface>()),
    );
    gh.factory<_i652.GetDailyEntryUseCase>(
      () => _i652.GetDailyEntryUseCase(
        gh<_i253.DailyRepositoryInterface>(),
        gh<_i380.QuranSessionInterface>(),
      ),
    );
    gh.lazySingleton<_i742.SyncAnnouncementUseCase>(
      () => _i742.SyncAnnouncementUseCase(
        gh<_i360.SettingsRepositoryInterface>(),
        gh<_i801.AnnouncementRemoteInterface>(),
      ),
    );
    gh.factory<_i687.LinkPhonesUseCase>(
      () => _i687.LinkPhonesUseCase(
        gh<_i360.SettingsRepositoryInterface>(),
        gh<_i801.AnnouncementRemoteInterface>(),
      ),
    );
    gh.lazySingleton<_i454.SendPingUseCase>(
      () => _i454.SendPingUseCase(
        gh<_i123.TelemetryInterface>(),
        gh<_i360.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i938.OpenStoreUpdateUseCase>(
      () => _i938.OpenStoreUpdateUseCase(gh<_i805.UpdateInterface>()),
    );
    gh.factory<_i1001.LoadTimesUseCase>(
      () => _i1001.LoadTimesUseCase(
        gh<_i494.TimesRepositoryInterface>(),
        gh<_i253.DailyRepositoryInterface>(),
        gh<_i360.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i62.SaveAnnouncementUseCase>(
      () =>
          _i62.SaveAnnouncementUseCase(gh<_i360.SettingsRepositoryInterface>()),
    );
    gh.factory<_i804.ReadSettingsUseCase>(
      () => _i804.ReadSettingsUseCase(gh<_i360.SettingsRepositoryInterface>()),
    );
    gh.factory<_i994.SaveSettingsUseCase>(
      () => _i994.SaveSettingsUseCase(gh<_i360.SettingsRepositoryInterface>()),
    );
    gh.factory<_i677.ChooseReadingUseCase>(
      () => _i677.ChooseReadingUseCase(gh<_i380.QuranSessionInterface>()),
    );
    gh.factory<_i1061.ChooseReciterUseCase>(
      () => _i1061.ChooseReciterUseCase(gh<_i380.QuranSessionInterface>()),
    );
    gh.factory<_i853.ManageVoiceUseCase>(
      () => _i853.ManageVoiceUseCase(gh<_i380.QuranSessionInterface>()),
    );
    gh.factory<_i992.SyncQuranUseCase>(
      () => _i992.SyncQuranUseCase(gh<_i380.QuranSessionInterface>()),
    );
    gh.factory<_i520.ControlQuranUseCase>(
      () => _i520.ControlQuranUseCase(
        gh<_i380.QuranSessionInterface>(),
        gh<_i360.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i491.CycleQuranOptionUseCase>(
      () => _i491.CycleQuranOptionUseCase(
        gh<_i380.QuranSessionInterface>(),
        gh<_i360.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i0.AnnouncementCubit>(
      () => _i0.AnnouncementCubit(
        gh<_i804.ReadSettingsUseCase>(),
        gh<_i62.SaveAnnouncementUseCase>(),
        gh<_i687.LinkPhonesUseCase>(),
        gh<_i742.SyncAnnouncementUseCase>(),
      ),
    );
    gh.factory<_i645.HomeCubit>(
      () => _i645.HomeCubit(
        gh<_i141.ReadBoardUseCase>(),
        gh<_i804.ReadSettingsUseCase>(),
        gh<_i994.SaveSettingsUseCase>(),
        gh<_i652.GetDailyEntryUseCase>(),
        gh<_i697.SyncTimesUseCase>(),
        gh<_i478.ChangePlaceUseCase>(),
        gh<_i362.LocatePlaceUseCase>(),
        gh<_i271.ListProvincesUseCase>(),
        gh<_i497.ListDistrictsUseCase>(),
        gh<_i54.ReadDeviceStatusUseCase>(),
        gh<_i868.RunDeviceActionUseCase>(),
        gh<_i352.CheckOnlineUseCase>(),
        gh<_i763.SendDeviceTextsUseCase>(),
        gh<_i982.CheckAppUpdateUseCase>(),
        gh<_i938.OpenStoreUpdateUseCase>(),
        gh<_i454.SendPingUseCase>(),
        gh<_i992.SyncQuranUseCase>(),
        gh<_i520.ControlQuranUseCase>(),
        gh<_i491.CycleQuranOptionUseCase>(),
        gh<_i1061.ChooseReciterUseCase>(),
        gh<_i677.ChooseReadingUseCase>(),
        gh<_i853.ManageVoiceUseCase>(),
        gh<_i303.ReadNetworkTimeUseCase>(),
        gh<_i378.DeviceInterface>(),
        gh<_i423.ListBackgroundsUseCase>(),
        gh<_i192.LoadBackgroundPreviewUseCase>(),
        gh<_i689.ChooseBackgroundUseCase>(),
        gh<_i911.ReadBackgroundUseCase>(),
        gh<_i648.ClearBackgroundsUseCase>(),
        gh<_i410.DownloadBackgroundsUseCase>(),
        gh<_i343.UpdateBackgroundsUseCase>(),
        gh<_i742.SyncAnnouncementUseCase>(),
        gh<_i380.QuranSessionInterface>(),
      ),
    );
    return this;
  }
}

class _$PlatformModule extends _i136.PlatformModule {}

class _$QuranModule extends _i198.QuranModule {}
