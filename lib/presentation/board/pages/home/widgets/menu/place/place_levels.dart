import 'package:either_dart/either.dart';
import 'package:flutter/foundation.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/place/country_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/place/place_level.dart';

/// The lists of the place picker and how one leads to the next ([open]).
///
/// A board in Türkiye starts with its provinces, "Other countries…" in front;
/// one abroad starts with the countries ([first]). A country without states
/// goes straight to its cities. With [letters] (a remote control) a list
/// longer than [_long] asks for the first letter before it (Türkiye stays in
/// front of the letters of the countries). Lists that were
/// loaded once are kept.
class PlaceLevels {
  PlaceLevels({
    required this.countries,
    required this.provinces,
    required this.districts,
    required this.current,
    required this.onPicked,
    required this.open,
    required this.letters,
  });

  static const int _long = 60;

  final Future<List<CountryEntity>> Function() countries;
  final Future<Either<Failure, List<ProvinceEntity>>> Function(CountryEntity)
  provinces;
  final Future<Either<Failure, List<PlaceEntity>>> Function(ProvinceEntity)
  districts;
  final PlaceEntity current;
  final ValueChanged<PlaceEntity> onPicked;
  final ValueChanged<PlaceLevel> open;
  final bool letters;
  final Map<CountryEntity, List<ProvinceEntity>> _provinces =
      <CountryEntity, List<ProvinceEntity>>{};

  PlaceLevel first() => current.abroad ? _countries() : _turkey();

  PlaceLevel _turkey() => PlaceLevel(
    title: strings.chooseProvince,
    hint: current.abroad ? null : strings.otherCountriesHint,
    load: () async => <(String, VoidCallback, bool)>[
      if (!current.abroad)
        (strings.otherCountries, () => open(_countries()), false),
      for (final ProvinceEntity p in await _provincesOf(PlaceRules.turkey))
        (
          p.label,
          () => open(_districts(p, strings.chooseDistrict(p.label))),
          p.name == current.province,
        ),
    ],
  );

  PlaceLevel _countries() => _byLetter(
    strings.chooseCountry,
    strings.chooseCountry,
    () async => <(String, VoidCallback, bool)>[
      for (final CountryEntity c in CountryCopy.sorted(await countries()))
        (CountryCopy.name(c), () => _enter(c), c.code == current.country),
    ],
    kept: ValueConstants.one,
  );

  Future<void> _enter(CountryEntity c) async {
    if (c == PlaceRules.turkey) return open(_turkey());
    final List<ProvinceEntity> states = await _provincesOf(c);
    final String name = CountryCopy.name(c);
    if (states.length == ValueConstants.one) {
      return open(_cities(states.single, name));
    }
    open(
      PlaceLevel(
        title: strings.chooseCity(name),
        load: () async => <(String, VoidCallback, bool)>[
          for (final ProvinceEntity p in states)
            (
              p.label,
              () => open(_cities(p, p.label)),
              c.code == current.country && p.name == current.province,
            ),
        ],
      ),
    );
  }

  PlaceLevel _cities(ProvinceEntity p, String area) => _byLetter(
    strings.chooseCity(area),
    strings.chooseLetter(area),
    _districts(p, strings.chooseCity(area)).load,
  );

  PlaceLevel _districts(ProvinceEntity p, String title) => PlaceLevel(
    title: title,
    load: () async => <(String, VoidCallback, bool)>[
      for (final PlaceEntity d in (await districts(
        p,
      )).fold((_) => const <PlaceEntity>[], (List<PlaceEntity> l) => l))
        (d.name, () => onPicked(d), d == current),
    ],
  );

  PlaceLevel _byLetter(
    String title,
    String ask,
    Future<List<(String, VoidCallback, bool)>> Function() load, {
    int kept = ValueConstants.zero,
  }) {
    late final PlaceLevel level;
    return level = PlaceLevel(
      title: title,
      load: () async {
        final List<(String, VoidCallback, bool)> all = await load();
        if (!letters || all.length <= _long) return all;
        level.title = ask;
        final Map<String, List<(String, VoidCallback, bool)>> groups =
            <String, List<(String, VoidCallback, bool)>>{};
        for (final (String, VoidCallback, bool) cell in all.skip(kept)) {
          (groups[_letter(cell.$1)] ??= <(String, VoidCallback, bool)>[]).add(
            cell,
          );
        }
        return <(String, VoidCallback, bool)>[
          ...all.take(kept),
          for (final MapEntry<String, List<(String, VoidCallback, bool)>> g
              in groups.entries)
            (
              g.key,
              () => open(PlaceLevel(title: title, load: () async => g.value)),
              g.value.any(((String, VoidCallback, bool) c) => c.$3),
            ),
        ];
      },
    );
  }

  static String _letter(String name) =>
      name.substring(ValueConstants.zero, ValueConstants.one);

  Future<List<ProvinceEntity>> _provincesOf(CountryEntity c) async =>
      _provinces[c] ??= (await provinces(c))
          .fold((_) => const <ProvinceEntity>[], (List<ProvinceEntity> l) => l);
}
