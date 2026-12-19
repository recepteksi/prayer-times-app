import 'dart:convert';
import 'dart:math';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_repository.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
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
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/times/enums/fajr_rule_enum.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/platform/file_store_interface.dart';

/// `settings.json` in the app's private storage (browser storage on the web).
///
/// The keys are the ones every TV in the field already has, so an update
/// keeps the owner's choices: `design`, `designTimes`, `designQuran`,
/// `colors`, `font`, `margin`, `fajrMode`, `fajrRemote`, `place`
/// (`{id, district, province}`), `language`, `quranReciter`, `quranPassage`,
/// `quranSurah`, `quranAyah`, `installId`, `locationAsked`, `quranMealScale`,
/// `quranArabicScale`, `background`, and since 1.18 the listening:
/// `quranVolume`, `quranSpeed`, `quranRepeat`, `quranRepeatTimes`,
/// `quranRepeatGap`, `quranRepeatSurah`, `quranRepeatFrom`, `quranRepeatTo`
/// (a count or silence not offered, or a volume outside 0–1, falls back or is
/// held to the bounds), and since 1.19 the announcement: `announcement`,
/// `announceCode`, `announceRev`, `announcePending` (the announcement design
/// with no text left falls back to the default design). A value that is missing or no
/// longer known falls back to [BoardSettingsReadModel.defaults]; the install
/// id is made once ([_idBytes] random bytes, hex) and kept. Up to 1.16.0
/// `quranTextScale` sized the Arabic and the meal together and the Arabic's own
/// size came on top of it: both sizes start from what that showed.
@LazySingleton(as: SettingsRepositoryInterface)
class SettingsRepository extends BaseRepository
    implements SettingsRepositoryInterface {
  SettingsRepository(AppStorage storage) : _store = storage.files;

  static const String _name = 'settings.json';
  static const int _idBytes = 8;
  static const int _byteValues = 256;
  static const int _hex = 16;

  final FileStoreInterface? _store;
  BoardSettingsReadModel? _current;

  @override
  BoardSettingsReadModel read() {
    final BoardSettingsReadModel? cached = _current;
    if (cached != null) return cached;
    final Map<String, Object?> v = guardSyncOr(_saved, <String, Object?>{});
    const BoardSettingsReadModel d = BoardSettingsReadModel.defaults;
    T pick<T extends Enum>(List<T> all, String key, T fallback) =>
        all.where((T e) => e.name == v[key]).firstOrNull ?? fallback;
    final String announcement = v['announcement'] as String? ?? d.announcement;
    ScreenDesignEnum design(String key, ScreenDesignEnum fallback) {
      final ScreenDesignEnum saved = pick(
        ScreenDesignEnum.values,
        key,
        fallback,
      );
      return saved == ScreenDesignEnum.announcement && announcement.isEmpty
          ? fallback
          : saved;
    }

    final String? id = v['installId'] as String?;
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
    final BoardSettingsReadModel settings = BoardSettingsReadModel(
      design: design('design', d.design),
      timesDesign: design('designTimes', d.timesDesign),
      quranDesign: pick(ScreenDesignEnum.values, 'designQuran', d.quranDesign),
      colors: pick(BoardColorsEnum.values, 'colors', d.colors),
      font: pick(BoardFontEnum.values, 'font', d.font),
      margin: pick(ScreenMarginEnum.values, 'margin', d.margin),
      fajrMode: pick(FajrModeEnum.values, 'fajrMode', d.fajrMode),
      fajrRemote: pick(FajrRuleEnum.values, 'fajrRemote', d.fajrRemote),
      place: _place(v['place']) ?? d.place,
      language: pick(BoardLanguageEnum.values, 'language', d.language),
      quranReciter: v['quranReciter'] as String?,
      quranPassage: v['quranPassage'] as int? ?? d.quranPassage,
      quranSurah: v['quranSurah'] as int? ?? d.quranSurah,
      quranAyah: v['quranAyah'] as int? ?? d.quranAyah,
      installId: id == null || id.isEmpty ? _newId() : id,
      locationAsked: v['locationAsked'] == true,
      quranMealScale: pick(TextScaleEnum.values, 'quranMealScale', oldText),
      quranArabicScale: v.containsKey('quranMealScale')
          ? arabic
          : TextScaleEnum.nearest(oldText.factor * arabic.factor),
      background: v['background'] as String? ?? d.background,
      quranVolume: ((v['quranVolume'] as num?)?.toDouble() ?? d.quranVolume)
          .clamp(0, ListeningRules.fullVolume)
          .toDouble(),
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
      quranRepeatSurah: v['quranRepeatSurah'] as int? ?? d.quranRepeatSurah,
      quranRepeatFrom: v['quranRepeatFrom'] as int? ?? d.quranRepeatFrom,
      quranRepeatTo: v['quranRepeatTo'] as int? ?? d.quranRepeatTo,
      announcement: announcement,
      announceCode: v['announceCode'] as String? ?? d.announceCode,
      announceRev: v['announceRev'] as int? ?? d.announceRev,
      announcePending: v['announcePending'] == true,
    );
    _current = settings;
    if (settings.installId != id) _save(settings);
    return settings;
  }

  @override
  void write(BoardSettingsReadModel settings) {
    if (settings == _current) return;
    _current = settings;
    _save(settings);
  }

  Map<String, Object?> _saved() => switch (_store?.read(_name)) {
    final String text =>
      (jsonDecode(text) as Map<Object?, Object?>).cast<String, Object?>(),
    null => <String, Object?>{},
  };

  void _save(BoardSettingsReadModel s) => guardSyncOr<void>(
    () => _store?.write(
      _name,
      jsonEncode(<String, Object?>{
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
        'announceCode': s.announceCode,
        'announceRev': s.announceRev,
        'announcePending': s.announcePending,
      }),
    ),
    null,
  );

  static int _oneOf(List<int> offered, Object? saved, int fallback) =>
      saved is int && offered.contains(saved) ? saved : fallback;

  static PlaceEntity? _place(Object? json) => switch (json) {
    {
      'id': final int id,
      'district': final String district,
      'province': final String province,
    } =>
      PlaceEntity(diyanetId: id, district: district, province: province),
    _ => null,
  };

  static String _newId() {
    final Random r = Random.secure();
    return List<String>.generate(
      _idBytes,
      (_) => r.nextInt(_byteValues).toRadixString(_hex).padLeft(2, '0'),
    ).join(CharConstants.empty);
  }
}
