import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// A language's name in the menu.
String boardLanguageCopy(BoardLanguageEnum language) => switch (language) {
  BoardLanguageEnum.tr => strings.languageTurkish,
  BoardLanguageEnum.en => strings.languageEnglish,
};
