import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/quran/read_models/voice_state_read_model.dart';
import 'package:prayer_times_tv/domain/times/enums/times_source_enum.dart';
import 'package:prayer_times_tv/domain/times/rules/times_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/touch_wording.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/notice/app_pill.dart';

/// Bottom-left corner: a small notice when the board is busy or needs
/// something — a download running, a voice being downloaded, an update being
/// installed, Wi-Fi needed for the times, the install permission, or a new
/// version waiting in Google Play / the App Store — never
/// a pop-up over the times. Nothing at all normally: the owner wanted all
/// the room for the times (the source credit is in the menu). There is no
/// permanent "auto-start permission missing" notice: on the PEAQ the
/// permission cannot be granted (home mode is used instead), so it would
/// never go away.
class FooterNotice extends StatelessWidget {
  const FooterNotice({required this.state, required this.quran, super.key});

  static const double _left = 20;
  static const double _bottom = 6;

  final HomeState state;
  final QuranSessionInterface? quran;

  @override
  Widget build(BuildContext context) {
    final String? voiceId = quran?.voices.downloadingId;
    final VoiceStateReadModel? voice = voiceId == null
        ? null
        : quran!.voices.stateOf(voiceId);
    final int daysLeft = state.board.officialDaysLeft;
    final (IconData, String)? notice = state.status.syncing
        ? (Icons.sync, strings.syncing)
        : voice != null
        ? (
            Icons.download,
            strings.voiceNotice(
              quran!.catalog.reciter(voiceId!)!.name(quran!.lang),
              '${voice.onDevice}',
              '${voice.total}',
            ),
          )
        : state.status.updateInstalling
        ? (Icons.system_update_alt, strings.updateInstallingNotice)
        : state.board.today.source == TimesSourceEnum.estimated
        ? (Icons.wifi_off, strings.calculatedConnectWifi)
        : daysLeft <= TimesRules.noticeDays
        ? (Icons.wifi_off, strings.dataEndsConnectWifi(daysLeft))
        : state.status.updateNeedsPermission && !state.board.device.canInstall
        ? (
            Icons.system_update_alt,
            TouchWording.on
                ? strings.updatePermissionNoticeTouch
                : strings.updatePermissionNotice,
          )
        : state.status.storeVersion.isNotEmpty
        ? (
            Icons.system_update_alt,
            strings.updateInStoreNotice(state.status.storeVersion),
          )
        : null;
    if (notice == null) return const SizedBox.shrink();
    return Positioned(
      left: _left,
      bottom: _bottom,
      child: AppPill(icon: notice.$1, text: notice.$2),
    );
  }
}
