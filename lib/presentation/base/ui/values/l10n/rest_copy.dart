import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// The menu's rest wording. On a TV it is the "keep the screen on" value
/// ([held]: the screen is held on), on the web the rest row's value (a
/// browser always holds the screen while the board shows).
String restCopy(BoardSettingsReadModel s, {required bool held}) {
  if (!held) return strings.off;
  if (s.nightRest && s.morningRest) return strings.screenBothRest;
  if (s.nightRest) return strings.screenNightRest;
  if (s.morningRest) return strings.screenMorningRest;
  return strings.on;
}
