import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// Countries as the menus write them: [name] in the board's language and the
/// list [sorted] by it, Türkiye kept first (the bundled list is in Turkish
/// order).
abstract final class CountryCopy {
  static const String _english = 'en';

  static bool get _inEnglish => strings.localeName == _english;

  static String name(CountryEntity c) => _inEnglish ? c.nameEn : c.name;

  static List<CountryEntity> sorted(List<CountryEntity> all) => !_inEnglish
      ? all
      : <CountryEntity>[
          ...all.take(1),
          ...all.skip(1).toList()..sort(
            (CountryEntity a, CountryEntity b) => a.nameEn.compareTo(b.nameEn),
          ),
        ];
}
