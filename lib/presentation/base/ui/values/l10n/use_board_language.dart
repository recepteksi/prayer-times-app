import 'package:flutter/widgets.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// Switches every word of the board to [BoardLanguageEnum] `language` at
/// once; the caller rebuilds.
void useBoardLanguage(BoardLanguageEnum language) =>
    strings = lookupAppLocalizations(Locale(language.name));
