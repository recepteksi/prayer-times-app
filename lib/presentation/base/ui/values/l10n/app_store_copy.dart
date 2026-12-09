import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/update/enums/app_store_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// The store a copy came from, by name (empty for the Drive / web copies).
String appStoreCopy(AppStoreEnum store) => switch (store) {
  AppStoreEnum.play => strings.storeGooglePlay,
  AppStoreEnum.apple => strings.storeAppStore,
  AppStoreEnum.none => CharConstants.empty,
};
