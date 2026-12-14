import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/device/enums/device_action_enum.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_control_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/voice_action_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/quran/read_models/voice_state_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/update/enums/app_store_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/app_store_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/board_colors_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/board_font_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/board_language_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/fajr_mode_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/quran_title_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/screen_design_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/screen_margin_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/string_lists.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/touch_wording.dart';
import 'package:quran_sync/quran_sync.dart';

/// The rows of the open menu, each a label and what OK does, built from the
/// state: the settings, the Quran menu (playback first, then what is read and
/// by whom, then the settings), the reciter list (✓ on the chosen one) or the
/// voices (inside the app / download (size) / downloading n of m (stop) /
/// downloaded (delete, asked twice)).
///
/// On a touch device ([TouchWording.on]) the "Kapat" / "Geri" rows are left
/// out: the phone sheet's ✕ and ← do that.
///
/// A press that cannot act now (a download already running) is ignored
/// rather than the row disabled: a disabled row cannot hold the focus.
/// [locationRow], [readingRow] and [backgroundRow] are where the focus goes
/// back to when the location, reading or background picker closes; [chosenReciterRow] is where the reciter
/// list and the voices open.
final class HomeMenuItems {
  HomeMenuItems(this.state, this.cubit) {
    final QuranSessionInterface? q = cubit.quran;
    rows = switch (state.menu) {
      BoardMenuEnum.quran when q != null => _quranItems(q),
      BoardMenuEnum.readers when q != null => _readerItems(q),
      BoardMenuEnum.voices when q != null => _voiceItems(q),
      _ => _settingsItems(),
    };
    chosenReciterRow = q == null
        ? ValueConstants.zero
        : q.catalog.reciters
              .indexWhere((Reciter r) => r.id == q.reciter?.id)
              .clamp(ValueConstants.zero, rows.length - ValueConstants.one);
  }

  static const double _bytesPerMb = 1e6;

  final HomeMenuState state;
  final HomeCubit cubit;
  late final List<(String, VoidCallback)> rows;
  int locationRow = ValueConstants.zero;
  int readingRow = ValueConstants.zero;
  int backgroundRow = ValueConstants.zero;
  late final int chosenReciterRow;

  BoardSettingsReadModel get _s => state.board.settings;

  static String mb(int bytes) => '${(bytes / _bytesPerMb).round()} MB';

  void _leaveThen(VoidCallback then) {
    cubit.closeMenu();
    then();
  }

  List<(String, VoidCallback)> _settingsItems() {
    final DeviceStatusReadModel d = state.board.device;
    final bool syncing = state.status.syncing;
    final bool checking = state.status.checkingUpdate;
    final List<(String, VoidCallback)> items = <(String, VoidCallback)>[
      if (cubit.quran != null && !_s.design.isQuran)
        (
          TouchWording.on ? strings.modeToQuranTouch : strings.modeToQuran,
          () => _leaveThen(cubit.switchMode),
        ),
      (
        strings.screenDesign(screenDesignCopy(_s.design)),
        () => _leaveThen(() => cubit.switchDesign(ValueConstants.one)),
      ),
      (strings.colorTheme(boardColorsCopy(_s.colors)), cubit.cycleColors),
      (strings.language(boardLanguageCopy(_s.language)), cubit.cycleLanguage),
      (strings.font(boardFontCopy(_s.font)), cubit.cycleFont),
      (
        strings.background(
          _s.hasPhoto ? strings.backgroundPhoto : strings.backgroundSky,
        ),
        cubit.openBackgrounds,
      ),
      if (d.tv)
        (strings.screenMargin(screenMarginCopy(_s.margin)), cubit.cycleMargin),
    ];
    backgroundRow = items.indexWhere(
      ((String, VoidCallback) row) => row.$2 == cubit.openBackgrounds,
    );
    locationRow = items.length;
    items.addAll(<(String, VoidCallback)>[
      (
        strings.location(state.board.place.label),
        () => syncing ? null : cubit.showMenu(BoardMenuEnum.place),
      ),
      if (!cubit.isWeb && d.canLocate)
        (strings.useMyLocation, () => syncing ? null : cubit.locatePlace()),
      (fajrModeCopy(_s), cubit.cycleFajrMode),
      (
        syncing ? strings.downloading : strings.updateNow,
        () => syncing ? null : cubit.syncNow(),
      ),
      if (cubit.isWeb) ...<(String, VoidCallback)>[
        (
          strings.fullScreen(strings.onOff(value: state.status.fullScreen)),
          () => cubit.deviceAction(DeviceActionEnum.toggleFullScreen),
        ),
        (
          checking ? strings.checkingAppUpdate : strings.checkAppUpdate,
          () => checking ? null : cubit.checkUpdateNow(),
        ),
      ] else ...<(String, VoidCallback)>[
        if (d.tv)
          (
            strings.autoStart(strings.onOff(value: d.autoStart)),
            () => cubit.deviceAction(
              d.autoStart
                  ? DeviceActionEnum.autoStartOff
                  : DeviceActionEnum.autoStartOn,
            ),
          ),
        if (d.tv && d.autoStart && !d.canOpen)
          (
            strings.grantAutoStart,
            () => cubit.deviceAction(DeviceActionEnum.openOverlaySettings),
          ),
        (
          strings.keepScreenOn(strings.onOff(value: d.keepScreenOn)),
          () => cubit.deviceAction(
            d.keepScreenOn
                ? DeviceActionEnum.keepScreenOnOff
                : DeviceActionEnum.keepScreenOnOn,
          ),
        ),
        if (d.tv && d.keepScreenOn && d.tvSleep > Duration.zero)
          (
            strings.tvSleepTimer(d.tvSleep.inMinutes),
            () => cubit.deviceAction(DeviceActionEnum.openSettings),
          ),
        if (d.tv) ...<(String, VoidCallback)>[
          (
            strings.otherApps,
            () => cubit.deviceAction(DeviceActionEnum.openOtherApps),
          ),
          (
            strings.dateSettings,
            () => cubit.deviceAction(DeviceActionEnum.openDateSettings),
          ),
          (
            strings.tvSettings,
            () => cubit.deviceAction(DeviceActionEnum.openSettings),
          ),
          (
            strings.homeMode(strings.onOff(value: d.homeMode)),
            () => cubit.deviceAction(
              d.homeMode
                  ? DeviceActionEnum.homeModeOff
                  : DeviceActionEnum.homeModeOn,
            ),
          ),
        ],
        if (d.selfUpdate || d.store != AppStoreEnum.none)
          (
            checking ? strings.checkingAppUpdate : strings.checkAppUpdate,
            () => checking ? null : cubit.checkUpdateNow(),
          ),
        if (d.store != AppStoreEnum.none &&
            state.status.storeVersion.isNotEmpty)
          (
            strings.updateFromStore(
              state.status.storeVersion,
              appStoreCopy(d.store),
            ),
            cubit.openStoreUpdate,
          ),
        if (d.selfUpdate && state.status.updateNeedsPermission && !d.canInstall)
          (
            strings.grantInstall,
            () => cubit.deviceAction(DeviceActionEnum.openInstallSettings),
          ),
      ],
      if (!TouchWording.on) (strings.close, cubit.closeMenu),
    ]);
    return items;
  }

  List<(String, VoidCallback)> _quranItems(QuranSessionInterface q) {
    final List<(String, VoidCallback)> items = <(String, VoidCallback)>[
      (strings.modeToTimes, () => _leaveThen(cubit.switchMode)),
      if (q.player.isActive) ...<(String, VoidCallback)>[
        (
          q.player.userPaused.value
              ? (TouchWording.on
                    ? strings.quranResumeTouch
                    : strings.quranResume)
              : (TouchWording.on
                    ? strings.quranPauseTouch
                    : strings.quranPause),
          () => _leaveThen(
            () => cubit.controlQuran(QuranControlEnum.togglePause),
          ),
        ),
        (
          strings.quranRestart,
          () => _leaveThen(() => cubit.controlQuran(QuranControlEnum.restart)),
        ),
      ],
      if (q.catalog.reciters.isNotEmpty)
        (
          strings.quranReciter(
            q.playingReciter?.name(q.lang) ?? CharConstants.empty,
          ),
          () => cubit.showMenu(BoardMenuEnum.readers),
        ),
    ];
    readingRow = items.length;
    items.addAll(<(String, VoidCallback)>[
      (
        strings.quranReading(quranTitleCopy(q.readingTitle)),
        () => cubit.showMenu(BoardMenuEnum.reading),
      ),
      (strings.quranVoices, () => cubit.showMenu(BoardMenuEnum.voices)),
      (
        strings.quranTextSize(_s.quranTextScale.percent),
        cubit.cycleQuranTextScale,
      ),
      (
        strings.quranArabicSize(_s.quranArabicScale.percent),
        cubit.cycleQuranArabicScale,
      ),
      (strings.openSettings, () => cubit.showMenu(BoardMenuEnum.settings)),
      if (!TouchWording.on) (strings.close, cubit.closeMenu),
    ]);
    return items;
  }

  List<(String, VoidCallback)> _readerItems(QuranSessionInterface q) =>
      <(String, VoidCallback)>[
        for (final Reciter r in q.catalog.reciters)
          (
            r.id == q.reciter?.id ? '✓ ${r.name(q.lang)}' : r.name(q.lang),
            () => cubit.chooseReciter(r.id),
          ),
        if (!TouchWording.on)
          (strings.back, () => cubit.showMenu(BoardMenuEnum.quran)),
      ];

  List<(String, VoidCallback)> _voiceItems(QuranSessionInterface q) =>
      <(String, VoidCallback)>[
        for (final Reciter r in q.catalog.reciters) _voiceItem(q, r),
        if (!TouchWording.on)
          (strings.back, () => cubit.showMenu(BoardMenuEnum.quran)),
      ];

  (String, VoidCallback) _voiceItem(QuranSessionInterface q, Reciter r) {
    final VoiceStateReadModel st = q.voices.stateOf(r.id);
    final bool chosen = r.id == q.reciter?.id;
    final String name = chosen ? '✓ ${r.name(q.lang)}' : r.name(q.lang);
    final String? size = r.downloads.every((Clip c) => c.bytes != null)
        ? mb(
            r.downloads.fold(
              ValueConstants.zero,
              (int a, Clip c) => a + c.bytes!,
            ),
          )
        : null;
    if (st.bundled || !q.voices.supported) {
      return (
        !chosen
            ? strings.voiceChoose(name)
            : q.voices.supported
            ? strings.voiceInApp(name)
            : strings.voiceOnline(name),
        () => cubit.chooseReciter(r.id, backToMenu: false),
      );
    }
    if (st.downloading) {
      return (
        strings.voiceDownloading(name, '${st.onDevice}', '${st.total}'),
        () => cubit.voiceAction(VoiceActionEnum.stop, r.id),
      );
    }
    if (st.complete) {
      return state.confirmDeleteId == r.id
          ? (
              (TouchWording.on
                  ? strings.voiceConfirmDeleteTouch
                  : strings.voiceConfirmDelete)(name),
              () => cubit.voiceAction(VoiceActionEnum.delete, r.id),
            )
          : (
              strings.voiceDownloaded(name, mb(st.bytes)),
              () => cubit.askDelete(r.id),
            );
    }
    void download() => cubit.voiceAction(VoiceActionEnum.download, r.id);
    if (st.error != null) return (strings.voiceError(name), download);
    if (st.onDevice > ValueConstants.zero) {
      return (
        strings.voicePartial(name, '${st.onDevice}', '${st.total}'),
        download,
      );
    }
    return (
      size == null
          ? strings.voiceDownloadUnknown(name)
          : strings.voiceDownload(name, size),
      download,
    );
  }
}
