import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/touch_wording.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:quran_sync/quran_sync.dart';

/// Passage title and reciter (on a TV, `QuranBoard.header`), then the reader
/// (current ayah, word highlighted, meal).
class QuranPanel extends StatelessWidget {
  const QuranPanel(this.b, {super.key});

  final Board b;

  @override
  Widget build(BuildContext context) {
    final q = b.quran;
    if (q == null) return const SizedBox.shrink();
    final style = QuranReaderStyle(
      text: AppPalette.ink,
      muted: AppPalette.muted,
      accent: AppPalette.accent,
      mealFontFamily: q.fontFamily,
      textScale: q.textScale,
      arabicScale: q.arabicScale,
    );
    final Widget panel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder(
          valueListenable: q.player.rangeIndex,
          builder: (_, i, _) => ValueListenableBuilder(
            valueListenable: q.player.hasAudio,
            builder: (_, audio, _) => ValueListenableBuilder(
              valueListenable: q.player.loading,
              builder: (_, loading, _) {
                final line = [
                  if (q.header) q.titleOf(i),
                  if (q.header && q.reciter.isNotEmpty && (audio || loading))
                    q.reciter,
                  if (!audio && !loading && q.player.isActive)
                    TouchWording.on
                        ? strings.quranNoAudioTouch
                        : strings.quranNoAudio,
                ];
                return line.isEmpty
                    ? const SizedBox.shrink()
                    : AppText(
                        line.join('  ·  '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppPalette.muted,
                          fontSize: 17,
                          letterSpacing: .3,
                        ),
                      );
              },
            ),
          ),
        ),
        if (q.downloadHint case final hint?)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: AppText(
              hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppPalette.muted, fontSize: 16),
            ),
          ),
        ValueListenableBuilder(
          valueListenable: q.player.userPaused,
          builder: (_, paused, _) => paused && q.header
              ? Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: AppText(
                    TouchWording.on
                        ? strings.quranPausedTouch
                        : strings.quranPaused,
                    style: TextStyle(color: AppPalette.accent, fontSize: 18),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        ValueListenableBuilder(
          valueListenable: q.player.loading,
          builder: (_, loading, _) => loading
              ? Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: AppText(
                    strings.quranLoading,
                    style: const TextStyle(
                      color: AppPalette.muted,
                      fontSize: 18,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        ValueListenableBuilder(
          valueListenable: q.player.needsGesture,
          builder: (_, needs, _) => needs
              ? Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: AppText(
                    TouchWording.on
                        ? strings.quranTapForSoundTouch
                        : strings.quranTapForSound,
                    style: TextStyle(color: AppPalette.accent, fontSize: 18),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: RepaintBoundary(
            child: QuranReaderView(
              text: q.text,
              position: q.player.position,
              lang: q.lang,
              style: style,
              idle: Center(
                child: AppText(
                  strings.quranStarting,
                  style: const TextStyle(color: AppPalette.muted, fontSize: 22),
                ),
              ),
            ),
          ),
        ),
      ],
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
