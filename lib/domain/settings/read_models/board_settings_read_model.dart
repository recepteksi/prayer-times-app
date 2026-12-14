import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_colors_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_font_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/fajr_mode_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_margin_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/text_scale_enum.dart';
import 'package:prayer_times_tv/domain/times/enums/fajr_rule_enum.dart';

/// Everything the owner chose, as one immutable snapshot that survives power
/// cycles and updates.
///
/// [design] is on screen; [timesDesign] and [quranDesign] are the last used in
/// each mode ([lastDesign] returns to them, [withDesign] records them).
/// [fajrRemote] is the last rule update.json sent; [fajrRule] is the one in
/// effect. [quranPassage] indexes the passage list, -1 meaning the whole
/// Quran, read on from [quranSurah] / [quranAyah]. [quranReciter] null means
/// the first reciter. [installId] is the random id of the anonymous ping.
/// [locationAsked]: a phone already asked once by itself for its location.
/// [quranTextScale] sizes the Quran's Arabic and meal together,
/// [quranArabicScale] the Arabic alone. [background] is the id of the
/// background photo in use; empty is the default sky.
/// [defaults] is a TV that never chose anything: the owner's pick of
/// 2026-11-21 (times list left, verse and hadith right), navy and gold,
/// Pendik.
final class BoardSettingsReadModel extends BaseReadModel {
  const BoardSettingsReadModel({
    required this.design,
    required this.timesDesign,
    required this.quranDesign,
    required this.colors,
    required this.font,
    required this.margin,
    required this.fajrMode,
    required this.fajrRemote,
    required this.place,
    required this.language,
    required this.quranPassage,
    required this.quranSurah,
    required this.quranAyah,
    required this.installId,
    this.quranReciter,
    this.locationAsked = false,
    this.quranTextScale = TextScaleEnum.p100,
    this.quranArabicScale = TextScaleEnum.p100,
    this.background = CharConstants.empty,
  });

  static const BoardSettingsReadModel defaults = BoardSettingsReadModel(
    design: ScreenDesignEnum.balanced,
    timesDesign: ScreenDesignEnum.balanced,
    quranDesign: ScreenDesignEnum.quranSide,
    colors: BoardColorsEnum.navyGold,
    font: BoardFontEnum.standard,
    margin: ScreenMarginEnum.none,
    fajrMode: FajrModeEnum.auto,
    fajrRemote: FajrRuleEnum.afterImsak,
    place: PlaceRules.home,
    language: BoardLanguageEnum.tr,
    quranPassage: 0,
    quranSurah: 1,
    quranAyah: 1,
    installId: CharConstants.empty,
  );

  final ScreenDesignEnum design;
  final ScreenDesignEnum timesDesign;
  final ScreenDesignEnum quranDesign;
  final BoardColorsEnum colors;
  final BoardFontEnum font;
  final ScreenMarginEnum margin;
  final FajrModeEnum fajrMode;
  final FajrRuleEnum fajrRemote;
  final PlaceEntity place;
  final BoardLanguageEnum language;
  final String? quranReciter;
  final int quranPassage;
  final int quranSurah;
  final int quranAyah;
  final String installId;
  final bool locationAsked;
  final TextScaleEnum quranTextScale;
  final TextScaleEnum quranArabicScale;
  final String background;

  bool get hasPhoto => background.isNotEmpty;

  FajrRuleEnum get fajrRule => fajrMode.fixed ?? fajrRemote;

  bool get wholeQuran => quranPassage < 0;

  ScreenDesignEnum lastDesign({required bool quran}) =>
      quran ? quranDesign : timesDesign;

  BoardSettingsReadModel withDesign(ScreenDesignEnum next) => copyWith(
    design: next,
    timesDesign: next.isQuran ? timesDesign : next,
    quranDesign: next.isQuran ? next : quranDesign,
  );

  BoardSettingsReadModel copyWith({
    ScreenDesignEnum? design,
    ScreenDesignEnum? timesDesign,
    ScreenDesignEnum? quranDesign,
    BoardColorsEnum? colors,
    BoardFontEnum? font,
    ScreenMarginEnum? margin,
    FajrModeEnum? fajrMode,
    FajrRuleEnum? fajrRemote,
    PlaceEntity? place,
    BoardLanguageEnum? language,
    String? quranReciter,
    int? quranPassage,
    int? quranSurah,
    int? quranAyah,
    String? installId,
    bool? locationAsked,
    TextScaleEnum? quranTextScale,
    TextScaleEnum? quranArabicScale,
    String? background,
  }) => BoardSettingsReadModel(
    design: design ?? this.design,
    timesDesign: timesDesign ?? this.timesDesign,
    quranDesign: quranDesign ?? this.quranDesign,
    colors: colors ?? this.colors,
    font: font ?? this.font,
    margin: margin ?? this.margin,
    fajrMode: fajrMode ?? this.fajrMode,
    fajrRemote: fajrRemote ?? this.fajrRemote,
    place: place ?? this.place,
    language: language ?? this.language,
    quranReciter: quranReciter ?? this.quranReciter,
    quranPassage: quranPassage ?? this.quranPassage,
    quranSurah: quranSurah ?? this.quranSurah,
    quranAyah: quranAyah ?? this.quranAyah,
    installId: installId ?? this.installId,
    locationAsked: locationAsked ?? this.locationAsked,
    quranTextScale: quranTextScale ?? this.quranTextScale,
    quranArabicScale: quranArabicScale ?? this.quranArabicScale,
    background: background ?? this.background,
  );

  @override
  List<Object?> get props => <Object?>[
    design,
    timesDesign,
    quranDesign,
    colors,
    font,
    margin,
    fajrMode,
    fajrRemote,
    place,
    language,
    quranReciter,
    quranPassage,
    quranSurah,
    quranAyah,
    installId,
    locationAsked,
    quranTextScale,
    quranArabicScale,
    background,
  ];
}
