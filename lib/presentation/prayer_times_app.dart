import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/home_page.dart';

/// The app: dark theme with Roboto (Android's own font, named so the tests
/// measure with the same one), the board's language — the one chosen in the
/// menu, not the TV's — and the board as its only page.
class PrayerTimesApp extends StatelessWidget {
  const PrayerTimesApp({required this.language, super.key});

  static const String _title = 'Prayer Times';
  static const String _font = 'Roboto';

  final BoardLanguageEnum language;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: _title,
    debugShowCheckedModeBanner: false,
    locale: Locale(language.name),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    theme: ThemeData(
      brightness: Brightness.dark,
      fontFamily: _font,
      scaffoldBackgroundColor: AppPalette.background,
    ),
    home: const HomePage(),
  );
}
