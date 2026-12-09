import 'package:flutter/widgets.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/generated/app_localizations.dart';

export 'package:prayer_times_tv/presentation/base/ui/values/l10n/generated/app_localizations.dart';

/// The board's words in its language (Turkish until the menu chooses
/// another; see `useBoardLanguage`). The board reads them outside the widget
/// tree too (dates, prayer names, painters), so they are one object rather
/// than a lookup through a `BuildContext`.
AppLocalizations strings = lookupAppLocalizations(const Locale('tr'));
