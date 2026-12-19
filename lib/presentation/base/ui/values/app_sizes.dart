/// The measurements outside the board's drawings.
///
/// The board is drawn on a fixed [canvasWidth] × [canvasHeight] canvas and
/// scaled to the screen (the TV: 960×540 logical pixels). The menu panel is
/// [menuWidth] wide ([quranMenuWidth] for the reciter and voice lists, [placeMenuWidth]
/// for the location picker, [readingMenuWidth] for the reading picker); the
/// pickers' grid is [pickerHeight] tall. On an upright screen (a phone) the
/// canvas is [portraitWidth] × [portraitHeight] and no panel is wider than
/// [portraitMenuWidth]. Text sizes of the menus and
/// controls are the [text…] steps.
abstract final class AppSizes {
  static const double canvasWidth = 1280;
  static const double focusRing = 2;
  static const double canvasHeight = 720;
  static const double portraitWidth = 720;
  static const double portraitHeight = 1280;
  static const double portraitMenuWidth = 680;
  static const double menuWidth = 1040;
  static const double quranMenuWidth = 640;
  static const double placeMenuWidth = 600;
  static const double readingMenuWidth = 1180;
  static const double pickerHeight = 500;
  static const double sheetHeight = .8;
  static const double pageWidth = 640;
  static const double slideScreensWidth = 300;
  static const double slideDetailWidth = 280;
  static const double slideshowWide = 900;
  static const int editorLines = 3;
  static const double textSmall = 15;
  static const double textBody = 17;
  static const double textButton = 18;
  static const double textNotice = 20;
  static const double textMode = 22;
  static const double textPickerTitle = 26;
  static const double textTitle = 28;
  static const double iconPill = 16;
  static const double iconBar = 32;
  static const double iconBarBig = 44;
  static const double iconMode = 28;
}
