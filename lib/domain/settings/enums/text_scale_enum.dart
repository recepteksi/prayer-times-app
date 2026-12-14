/// A Quran text size, as in the Quran app: [factor] times the size fitted to
/// the screen. One setting scales the Arabic and the meal together, another
/// only the Arabic.
enum TextScaleEnum {
  p80(.8),
  p90(.9),
  p100(1),
  p115(1.15),
  p130(1.3),
  p150(1.5);

  const TextScaleEnum(this.factor);

  final double factor;

  static const int _percent = 100;

  int get percent => (factor * _percent).round();
}
