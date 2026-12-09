import 'package:prayer_times_tv/domain/update/enums/update_result_enum.dart';
import 'package:prayer_times_tv/domain/update/read_models/update_check_read_model.dart';

/// The app update, one check for every kind of copy: update.json on Google
/// Drive names the newest APK, which the Android side downloads, verifies and
/// installs; the web version reloads a newer build; a Google Play or App
/// Store copy is never replaced by the app — the check asks that store for
/// its newest version ([UpdateResultEnum.inStore]) and [openStore] opens the
/// store's own update (false when it could not). [check] never fails (a
/// failed check is [UpdateResultEnum.error]); `force` is a check the owner
/// asked for.
abstract interface class UpdateInterface {
  Future<UpdateCheckReadModel> check({required bool force});

  Future<bool> openStore();
}
