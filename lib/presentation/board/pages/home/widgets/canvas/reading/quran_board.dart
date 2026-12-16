import 'package:quran_sync/quran_sync.dart';

/// What the Quran designs need from the home screen.
///
/// [reciter]: Reciter's name, or empty when there is no audio at all.
/// [Function]: Passage title for the queue index being read ("Bakara 1-5").
/// [downloadHint]: "Listen offline: download the voice" while it is not on the device.
/// [header]: Passage title, reciter and "press ▶ to start" above the reader;
/// false on a phone, tablet or computer, whose control bar and Kur'an menu
/// show them (the owner, 2026-12-14). A TV keeps them.
/// [arabicScale], [mealScale]: the two text sizes, each on its own.
class QuranBoard {
  const QuranBoard({
    required this.text,
    required this.player,
    required this.lang,
    required this.reciter,
    required this.titleOf,
    required this.fontFamily,
    this.downloadHint,
    this.header = true,
    this.arabicScale = 1,
    this.mealScale = 1,
  });

  final QuranText text;
  final QuranPlayer player;
  final QuranLang lang;

  final String reciter;

  final String Function(int rangeIndex) titleOf;
  final String fontFamily;

  final String? downloadHint;

  final bool header;

  final double arabicScale;
  final double mealScale;
}
