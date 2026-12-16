import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/touch_wording.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/quran_board.dart';
import 'package:quran_sync/quran_sync.dart';

/// The reader (current ayah, word highlighted, meal) on the panel's full
/// height. The surah line is under the text and also carries [_caption]: loading,
/// paused, or (on a TV, `QuranBoard.header`) the passage and its reciter. Only what
/// the viewer has to act on ([_notice]) takes a line of its own, at the bottom.
class QuranPanel extends StatelessWidget {
  const QuranPanel(this.b, {super.key});

  final Board b;

  static String? _caption(QuranBoard q) {
    final QuranPlayer p = q.player;
    if (p.loading.value) return strings.quranLoading;
    if (!q.header) return null;
    if (p.userPaused.value) {
      return TouchWording.on ? strings.quranPausedTouch : strings.quranPaused;
    }
    return [
      q.titleOf(p.rangeIndex.value),
      if (q.reciter.isNotEmpty && p.hasAudio.value) q.reciter,
    ].join('  ·  ');
  }

  static String? _notice(QuranBoard q) {
    final QuranPlayer p = q.player;
    if (p.needsGesture.value) {
      return TouchWording.on
          ? strings.quranTapForSoundTouch
          : strings.quranTapForSound;
    }
    if (!p.hasAudio.value && !p.loading.value && p.isActive) {
      return TouchWording.on ? strings.quranNoAudioTouch : strings.quranNoAudio;
    }
    return q.downloadHint;
  }

  @override
  Widget build(BuildContext context) {
    final q = b.quran;
    if (q == null) return const SizedBox.shrink();
    final Widget panel = ListenableBuilder(
      listenable: Listenable.merge([
        q.player.rangeIndex,
        q.player.hasAudio,
        q.player.loading,
        q.player.userPaused,
        q.player.needsGesture,
      ]),
      builder: (_, _) {
        final String? notice = _notice(q);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: RepaintBoundary(
                child: QuranReaderView(
                  text: q.text,
                  position: q.player.position,
                  lang: q.lang,
                  caption: _caption(q),
                  style: QuranReaderStyle(
                    text: AppPalette.ink,
                    muted: AppPalette.muted,
                    accent: AppPalette.accent,
                    mealFontFamily: q.fontFamily,
                    arabicScale: q.arabicScale,
                    mealScale: q.mealScale,
                    headerAtBottom: true,
                  ),
                  idle: Center(
                    child: AppText(
                      strings.quranStarting,
                      style: const TextStyle(
                        color: AppPalette.muted,
                        fontSize: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (notice != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: AppText(
                  notice,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: q.player.needsGesture.value
                        ? AppPalette.accent
                        : AppPalette.muted,
                    fontSize: 17,
                  ),
                ),
              ),
          ],
        );
      },
    );
    return AppPalette.photo
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: AppPalette.box,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(padding: const EdgeInsets.all(16), child: panel),
          )
        : panel;
  }
}
