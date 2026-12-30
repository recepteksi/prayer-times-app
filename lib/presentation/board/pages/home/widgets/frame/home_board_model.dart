import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/quran/read_models/voice_state_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/quran/quran_title_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/touch_wording.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/quran_board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/home_menu_items.dart';
import 'package:quran_sync/quran_sync.dart';

/// What the board's designs draw, made from the Cubit's state: times,
/// place, daily texts, the announcement, the forecast and, with the Quran, its text, player
/// and reader; `header` is false on touch and in the desktop app (they show
/// their own bars). The Quran line offers the reader's download (with its
/// size) when the voice is not on the device yet.
abstract final class HomeBoardModel {
  static Board of(HomeCubit cubit, HomeState state, {required bool header}) {
    final BoardSettingsReadModel s = state.board.settings;
    final QuranSessionInterface? q = cubit.quran;
    return Board(
      now: cubit.clock.value,
      clock: cubit.clock,
      today: state.board.today,
      schedule: state.board.schedule,
      place: state.board.place.label,
      daily: state.board.daily,
      fajrPrayer: state.board.fajrPrayer,
      announcement: s.announcement,
      weather: state.board.weather,
      quran: q == null
          ? null
          : QuranBoard(
              text: q.text,
              player: q.player,
              lang: q.lang,
              reciter: q.playingReciter?.name(q.lang) ?? CharConstants.empty,
              titleOf: (int i) => quranTitleCopy(q.titleOf(i)),
              fontFamily: s.font.family,
              downloadHint: _downloadHint(q),
              header: header,
              mealScale: s.quranMealScale.factor,
              arabicScale: s.quranArabicScale.factor,
            ),
    );
  }

  static String? _downloadHint(QuranSessionInterface q) {
    final Reciter? r = q.reciter;
    if (r == null || !q.voices.supported) return null;
    final VoiceStateReadModel st = q.voices.stateOf(r.id);
    if (st.bundled || st.complete || st.downloading) return null;
    final String size = r.downloads.every((Clip c) => c.bytes != null)
        ? HomeMenuItems.mb(
            r.downloads.fold(
              ValueConstants.zero,
              (int a, Clip c) => a + c.bytes!,
            ),
          )
        : CharConstants.empty;
    return TouchWording.on
        ? strings.quranOfferDownloadTouch(size)
        : strings.quranOfferDownload(size);
  }
}
