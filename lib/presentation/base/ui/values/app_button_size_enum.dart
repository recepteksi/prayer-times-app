/// The three sizes of the focusable menu button: a settings or Quran menu
/// row ([menu]), a location cell ([place]) and a reading or ayah cell
/// ([choice]). [fontSize], [paddingX], [paddingY], [minHeight] and [radius]
/// are its measurements.
enum AppButtonSizeEnum {
  menu(18, 18, 10, 36, 12),
  place(17, 14, 9, 36, 10),
  choice(16, 12, 8, 34, 10);

  const AppButtonSizeEnum(
    this.fontSize,
    this.paddingX,
    this.paddingY,
    this.minHeight,
    this.radius,
  );

  final double fontSize;
  final double paddingX;
  final double paddingY;
  final double minHeight;
  final double radius;
}
