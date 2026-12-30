import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/remote/cubit/manage_tv/manage_tv_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/place/country_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/choice_sheet.dart';

/// The TV's place, asked list by list: the country (when the TV knows more
/// than Türkiye), the province or state (when there are several), the
/// district or city. Null when a sheet is closed without a choice.
abstract final class PlaceSheets {
  static Future<PlaceEntity?> pick(
    BuildContext context,
    ManageTvCubit cubit,
    PlaceEntity current,
  ) async {
    final List<CountryEntity> countries = CountryCopy.sorted(
      await cubit.countries(),
    );
    if (!context.mounted) return null;
    final CountryEntity? country = await _one<CountryEntity>(
      context,
      strings.chooseCountry,
      <(String, CountryEntity)>[
        for (final CountryEntity c in countries) (CountryCopy.name(c), c),
      ],
      current:
          countries
              .where((CountryEntity c) => c.code == current.country)
              .firstOrNull ??
          countries.first,
    );
    if (country == null) return null;
    final List<ProvinceEntity> provinces = (await cubit.provinces(
      country,
    )).fold((_) => const <ProvinceEntity>[], (List<ProvinceEntity> all) => all);
    if (!context.mounted) return null;
    final ProvinceEntity? province = await _one<ProvinceEntity>(
      context,
      strings.location(current.label),
      <(String, ProvinceEntity)>[
        for (final ProvinceEntity p in provinces) (p.label, p),
      ],
    );
    if (province == null) return null;
    final List<PlaceEntity> places = (await cubit.districts(province))
        .fold((_) => const <PlaceEntity>[], (List<PlaceEntity> all) => all);
    if (!context.mounted) return null;
    return ChoiceSheet.pick<PlaceEntity>(
      context,
      title: province.label.isEmpty
          ? CountryCopy.name(country)
          : province.label,
      choices: <(String, PlaceEntity)>[
        for (final PlaceEntity p in places) (p.name, p),
      ],
      current: current,
    );
  }

  static Future<T?> _one<T>(
    BuildContext context,
    String title,
    List<(String, T)> choices, {
    T? current,
  }) async => choices.length == ValueConstants.one
      ? choices.single.$2
      : ChoiceSheet.pick<T>(
          context,
          title: title,
          choices: choices,
          current: current,
        );
}
