import 'package:quran_sync/quran_sync.dart';

/// What the Quran designs need from the home screen.
///
/// [reciter]: Reciter's name, or empty when there is no audio at all.
/// [Function]: Passage title for the queue index being read ("Bakara 1-5").
/// [downloadHint]: "Listen offline: download the voice" while it is not on the device.
class QuranBoard {
  const QuranBoard({
    required this.text,
    required this.player,
    required this.lang,
    required this.reciter,
    required this.titleOf,
    required this.fontFamily,
    this.downloadHint,
  });

  final QuranText text;
  final QuranPlayer player;
  final QuranLang lang;

  final String reciter;

  final String Function(int rangeIndex) titleOf;
  final String fontFamily;

  final String? downloadHint;
}
