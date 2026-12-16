/// A Quran text size, as in the Quran app: [factor] times the size fitted to
/// the screen. The Arabic and the meal each have their own. [nearest] is the
/// one closest to a size.
enum TextScaleEnum {
  p80(.8),
  p90(.9),
  p100(1),
  p115(1.15),
  p130(1.3),
  p150(1.5),
  p175(1.75),
  p200(2);

  const TextScaleEnum(this.factor);

  final double factor;

  static const int _percent = 100;

  static TextScaleEnum nearest(double factor) => values.reduce(
    (TextScaleEnum a, TextScaleEnum b) =>
        (a.factor - factor).abs() <= (b.factor - factor).abs() ? a : b,
  );

  int get percent => (factor * _percent).round();
}
