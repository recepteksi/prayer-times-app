/// Type face of the board. [family] is the bundled font family: Roboto is
/// Android's own (bundled for the web), the others are variable fonts with
/// Latin and Turkish, their line metrics patched to Roboto's so the fixed
/// layouts hold.
enum BoardFontEnum {
  standard('Roboto'),
  serif('NotoSerif'),
  rounded('Rubik');

  const BoardFontEnum(this.family);

  final String family;
}
