import 'dart:math' as math;

/// The listening choices the Kur'an menu steps through, as in the Quran app.
///
/// [volumes] are the menu's volume steps (the control bar and the remote
/// move it by smaller steps); [nextVolume] is the next lower step, from the
/// lowest back to full. [repeatTimes] are the repeat counts ([endless] = until
/// stopped); [repeatGaps] the silences before a repeat, in seconds. A new
/// range takes the ayah being read and [rangeExtra] more ([newRangeEnd]);
/// [nextRangeEnd] adds one ayah, and after the last one of the surah or
/// passage starts again at one ayah.
abstract final class ListeningRules {
  static const double fullVolume = 1;

  static const List<double> volumes = <double>[1, .75, .5, .25];

  static const int endless = 0;

  static const List<int> repeatTimes = <int>[endless, 2, 3, 5, 7, 10];

  static const int noGap = 0;

  static const List<int> repeatGaps = <int>[noGap, 2, 5, 10];

  static const int msPerSecond = 1000;

  static const int rangeExtra = 2;

  static const int percent = 100;

  static const double _same = .001;

  static double nextVolume(double current) =>
      volumes.where((double v) => v < current - _same).firstOrNull ??
      fullVolume;

  static int newRangeEnd(int from, int last) =>
      math.min(from + rangeExtra, last);

  static int nextRangeEnd(int from, int to, int last) =>
      to >= last ? from : to + 1;

  static int volumePercent(double volume) => (volume * percent).round();
}
