import 'package:prayer_times_tv/domain/board/enums/board_message_enum.dart';
import 'package:prayer_times_tv/domain/board/read_models/board_message_read_model.dart';
import 'package:prayer_times_tv/domain/update/enums/app_store_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/app_store_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// A menu message in words.
String boardMessageCopy(BoardMessageReadModel m) => switch (m.kind) {
  BoardMessageEnum.downloading => strings.downloadingFromDiyanet,
  BoardMessageEnum.daysSaved => strings.daysSaved(m.count),
  BoardMessageEnum.alreadyUpToDate => strings.alreadyUpToDate,
  BoardMessageEnum.downloadFailed => strings.downloadFailed,
  BoardMessageEnum.checkingUpdate => strings.checkingAppUpdate,
  BoardMessageEnum.updateNotConfigured => strings.appUpdateNotConfigured,
  BoardMessageEnum.appUpToDate => strings.appUpToDate,
  BoardMessageEnum.updateInstalling => strings.appUpdateInstalling(m.detail),
  BoardMessageEnum.updateNeedsPermission => strings.appUpdateNeedsPermission(
    m.detail,
    m.reason,
  ),
  BoardMessageEnum.updateBlocked => strings.appUpdateBlocked(
    m.detail,
    m.reason,
  ),
  BoardMessageEnum.updateInStore => strings.appUpdateInStore(
    m.detail,
    appStoreCopy(
      AppStoreEnum.values.asNameMap()[m.reason] ?? AppStoreEnum.none,
    ),
  ),
  BoardMessageEnum.storeNotOpened => strings.storeNotOpened,
  BoardMessageEnum.updateFailed => strings.appUpdateFailed,
  BoardMessageEnum.updateCheckFailed => strings.appUpdateCheckFailed(m.reason),
  BoardMessageEnum.placeDownloading => strings.placeDownloading(m.detail),
  BoardMessageEnum.placeChanged => strings.placeChanged(m.detail),
  BoardMessageEnum.placeNeedsInternet => strings.placeNeedsInternet(m.detail),
  BoardMessageEnum.locating => strings.locating,
  BoardMessageEnum.locationSame => strings.locationSame(m.detail),
  BoardMessageEnum.locationDenied => strings.locationDenied,
  BoardMessageEnum.locationOff => strings.locationOff,
  BoardMessageEnum.locationFailed => strings.locationFailed,
  BoardMessageEnum.locationOutside => strings.locationOutside,
  BoardMessageEnum.backgroundDownloading => strings.backgroundDownloading(
    m.detail,
  ),
  BoardMessageEnum.backgroundFailed => strings.backgroundFailed(m.detail),
  BoardMessageEnum.backgroundsCleared => strings.backgroundsCleared,
  BoardMessageEnum.backgroundsUpdating => strings.backgroundsLoading,
};
