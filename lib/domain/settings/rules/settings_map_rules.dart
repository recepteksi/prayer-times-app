import 'package:prayer_times_tv/domain/announcement/rules/announcement_rules.dart';
import 'package:prayer_times_tv/domain/background/rules/background_rules.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/quran/enums/reading_speed_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/repeat_mode_enum.dart';
import 'package:prayer_times_tv/domain/quran/rules/listening_rules.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_colors_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_font_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/fajr_mode_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_margin_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/text_scale_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/slideshow_rules.dart';
import 'package:prayer_times_tv/domain/times/enums/fajr_rule_enum.dart';

/// The settings as a JSON map: the shape of `settings.json`, and of what a
/// TV and its paired phones send each other.
///
/// The keys are the ones every TV in the field already has: `design`,
/// `designTimes`, `designQuran`, `colors`, `font`, `margin`, `fajrMode`,
/// `fajrRemote`, `place` (`{id, district, province}`, outside Türkiye also
/// `country`, `zone`, `lat`, `lon`), `language`,
/// `quranReciter`, `quranPassage`, `quranSurah`, `quranAyah`, `installId`,
/// `locationAsked`, `quranMealScale`, `quranArabicScale`, `background`, since
/// 1.18 the listening: `quranVolume`, `quranSpeed`, `quranRepeat`,
/// `quranRepeatTimes`, `quranRepeatGap`, `quranRepeatSurah`,
/// `quranRepeatFrom`, `quranRepeatTo`, and since 1.19 `announcement` and
/// `slideshow` (`SlideshowRules.toMap`) and `nightRest`, since 1.20
/// `morningRest`.
/// [fromMap] never fails: a value that is missing, of the wrong type or no
/// longer known falls back to [BoardSettingsReadModel.defaults] (a count or
/// silence not offered, or a volume outside 0–1, falls back or is held to the
/// bounds; the announcement design with no text left falls back to the
/// default design); a missing install id is `newId`. Up to 1.16.0
/// `quranTextScale` sized the Arabic and the meal together and the Arabic's
/// own size came on top of it: both sizes start from what that showed.
/// [merge] lays a phone's [phoneKeys] over a snapshot through the same
/// checks, so a phone can send nothing a settings file could not hold (an
/// announcement is cut to its limits, a photo id must be a plain id);
/// [plain] leaves out the [fetchedKeys], which the board must fetch before
/// they take effect (a place's times, a reciter's voice, a photo) or check
/// first (a reading: the TV's passages and the Quran's ayahs). [abroadKey] is
/// in a TV's report only: it knows places outside Türkiye (since 1.25); an
/// older TV would show their times on Türkiye's clock.
abstract final class SettingsMapRules {
  static const String abroadKey = 'abroad';

  static const List<String> fetchedKeys = <String>[
    'place',
    'quranReciter',
    'background',
    'quranPassage',
    'quranSurah',
    'quranAyah',
  ];

  static const List<String> phoneKeys = <String>[
    'design',
    'colors',
    'font',
    'margin',
    'fajrMode',
    'place',
    'language',
    'quranReciter',
    'quranPassage',
    'quranSurah',
    'quranAyah',
    'quranMealScale',
    'quranArabicScale',
    'background',
    'quranVolume',
    'quranSpeed',
    'announcement',
    'slideshow',
    'nightRest',
    'morningRest',
  ];

  static Map<String, Object?> toMap(BoardSettingsReadModel s) =>
      <String, Object?>{
        'design': s.design.name,
        'designTimes': s.timesDesign.name,
        'designQuran': s.quranDesign.name,
        'colors': s.colors.name,
        'font': s.font.name,
        'margin': s.margin.name,
        'fajrMode': s.fajrMode.name,
        'fajrRemote': s.fajrRemote.name,
        'place': <String, Object>{
          'id': s.place.diyanetId,
          'district': s.place.district,
          'province': s.place.province,
          if (s.place.abroad) ...<String, Object>{
            'country': s.place.country,
            'zone': s.place.zone,
            'lat': ?s.place.latitude,
            'lon': ?s.place.longitude,
          },
        },
        'language': s.language.name,
        'quranReciter': s.quranReciter,
        'quranPassage': s.quranPassage,
        'quranSurah': s.quranSurah,
        'quranAyah': s.quranAyah,
        'installId': s.installId,
        'locationAsked': s.locationAsked,
        'quranMealScale': s.quranMealScale.name,
        'quranArabicScale': s.quranArabicScale.name,
        'background': s.background,
        'quranVolume': s.quranVolume,
        'quranSpeed': s.quranSpeed.name,
        'quranRepeat': s.quranRepeat.name,
        'quranRepeatTimes': s.quranRepeatTimes,
        'quranRepeatGap': s.quranRepeatGap,
        'quranRepeatSurah': s.quranRepeatSurah,
        'quranRepeatFrom': s.quranRepeatFrom,
        'quranRepeatTo': s.quranRepeatTo,
        'announcement': s.announcement,
        'slideshow': SlideshowRules.toMap(s.slideshow),
        'nightRest': s.nightRest,
        'morningRest': s.morningRest,
      };

  static BoardSettingsReadModel fromMap(
    Map<String, Object?> v, {
    required String Function() newId,
  }) {
    const BoardSettingsReadModel d = BoardSettingsReadModel.defaults;
    T pick<T extends Enum>(List<T> all, String key, T fallback) =>
        all.where((T e) => e.name == v[key]).firstOrNull ?? fallback;
    final String announcement = AnnouncementRules.clean(
      _text(v['announcement'], d.announcement),
    );
    ScreenDesignEnum design(String key, ScreenDesignEnum fallback) {
      final ScreenDesignEnum saved = pick(
        ScreenDesignEnum.values,
        key,
        fallback,
      );
      return saved.slideOnly ||
              saved == ScreenDesignEnum.announcement && announcement.isEmpty
          ? fallback
          : saved;
    }

    final String id = _text(v['installId'], d.installId);
    final TextScaleEnum oldText = pick(
      TextScaleEnum.values,
      'quranTextScale',
      d.quranMealScale,
    );
    final TextScaleEnum arabic = pick(
      TextScaleEnum.values,
      'quranArabicScale',
      d.quranArabicScale,
    );
    final Object? reciter = v['quranReciter'];
    return BoardSettingsReadModel(
      design: design('design', d.design),
      timesDesign: design('designTimes', d.timesDesign),
      quranDesign: pick(ScreenDesignEnum.values, 'designQuran', d.quranDesign),
      colors: pick(BoardColorsEnum.values, 'colors', d.colors),
      font: pick(BoardFontEnum.values, 'font', d.font),
      margin: pick(ScreenMarginEnum.values, 'margin', d.margin),
      fajrMode: pick(FajrModeEnum.values, 'fajrMode', d.fajrMode),
      fajrRemote: pick(FajrRuleEnum.values, 'fajrRemote', d.fajrRemote),
      place: place(v['place']) ?? d.place,
      language: pick(BoardLanguageEnum.values, 'language', d.language),
      quranReciter: reciter is String && reciter.isNotEmpty ? reciter : null,
      quranPassage: _int(v['quranPassage'], d.quranPassage),
      quranSurah: _int(v['quranSurah'], d.quranSurah),
      quranAyah: _int(v['quranAyah'], d.quranAyah),
      installId: id.isEmpty ? newId() : id,
      locationAsked: v['locationAsked'] == true,
      quranMealScale: pick(TextScaleEnum.values, 'quranMealScale', oldText),
      quranArabicScale: v.containsKey('quranMealScale')
          ? arabic
          : TextScaleEnum.nearest(oldText.factor * arabic.factor),
      background: BackgroundRules.clean(_text(v['background'], d.background)),
      quranVolume: switch (v['quranVolume']) {
        final num n => n.toDouble(),
        _ => d.quranVolume,
      }.clamp(0, ListeningRules.fullVolume).toDouble(),
      quranSpeed: pick(ReadingSpeedEnum.values, 'quranSpeed', d.quranSpeed),
      quranRepeat: pick(RepeatModeEnum.values, 'quranRepeat', d.quranRepeat),
      quranRepeatTimes: _oneOf(
        ListeningRules.repeatTimes,
        v['quranRepeatTimes'],
        d.quranRepeatTimes,
      ),
      quranRepeatGap: _oneOf(
        ListeningRules.repeatGaps,
        v['quranRepeatGap'],
        d.quranRepeatGap,
      ),
      quranRepeatSurah: _int(v['quranRepeatSurah'], d.quranRepeatSurah),
      quranRepeatFrom: _int(v['quranRepeatFrom'], d.quranRepeatFrom),
      quranRepeatTo: _int(v['quranRepeatTo'], d.quranRepeatTo),
      announcement: announcement,
      slideshow: SlideshowRules.fromMap(v['slideshow']),
      nightRest: v['nightRest'] == true,
      morningRest: v['morningRest'] == true,
    );
  }

  static BoardSettingsReadModel merge(
    BoardSettingsReadModel s,
    Map<String, Object?> patch,
  ) {
    final Map<String, Object?> sent = <String, Object?>{
      for (final MapEntry<String, Object?> e in patch.entries)
        if (phoneKeys.contains(e.key)) e.key: e.value,
    };
    final BoardSettingsReadModel next = fromMap(<String, Object?>{
      ...toMap(s),
      ...sent,
    }, newId: () => s.installId);
    return next.withDesign(next.design);
  }

  static Map<String, Object?> plain(Map<String, Object?> patch) =>
      <String, Object?>{
        for (final MapEntry<String, Object?> e in patch.entries)
          if (!fetchedKeys.contains(e.key)) e.key: e.value,
      };

  static PlaceEntity? place(Object? json) => switch (json) {
    {
      'id': final int id,
      'district': final String district,
      'province': final String province,
      'country': final String country,
      'zone': final String zone,
    } =>
      PlaceEntity(
        diyanetId: id,
        district: district,
        province: province,
        country: country,
        zone: zone,
        latitude: _double(json['lat']),
        longitude: _double(json['lon']),
      ),
    {
      'id': final int id,
      'district': final String district,
      'province': final String province,
    } =>
      PlaceEntity(diyanetId: id, district: district, province: province),
    _ => null,
  };

  static double? _double(Object? v) => v is num ? v.toDouble() : null;

  static String _text(Object? v, String fallback) => v is String ? v : fallback;

  static int _int(Object? v, int fallback) => v is int ? v : fallback;

  static int _oneOf(List<int> offered, Object? saved, int fallback) =>
      saved is int && offered.contains(saved) ? saved : fallback;
}
