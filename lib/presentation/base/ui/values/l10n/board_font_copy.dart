import 'package:prayer_times_tv/domain/settings/enums/board_font_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// A board font's name in the menu.
String boardFontCopy(BoardFontEnum font) => switch (font) {
  BoardFontEnum.standard => strings.fontStandard,
  BoardFontEnum.serif => strings.fontSerif,
  BoardFontEnum.rounded => strings.fontRounded,
};
