/// A calm inset kept clear around the whole board: many TVs crop the picture
/// at the edges (overscan). [fraction] is per edge, of the screen's width and
/// height; [none] keeps the full-bleed look.
enum ScreenMarginEnum {
  none(0),
  small(.02),
  medium(.04),
  large(.06);

  const ScreenMarginEnum(this.fraction);

  final double fraction;
}
