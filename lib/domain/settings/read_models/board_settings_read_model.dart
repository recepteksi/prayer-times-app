import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';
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
import 'package:prayer_times_tv/domain/settings/read_models/slideshow_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_rules.dart';
import 'package:prayer_times_tv/domain/settings/rules/slideshow_rules.dart';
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
/// [quranArabicScale] and [quranMealScale] size the Quran's Arabic and its
/// meal, each on its own. Listening, as in the Quran app: [quranVolume]
/// (0–1, on top of the device's), [quranSpeed], the repeater's [quranRepeat]
/// mode, [quranRepeatTimes] (`ListeningRules.endless` = until stopped),
/// [quranRepeatGap] seconds of silence before a repeat, and the range
/// [quranRepeatSurah]:[quranRepeatFrom]-[quranRepeatTo]. Their defaults read
/// on without end at full volume, as the board did before. [background] is the id of the
/// background photo in use; empty is the default sky.
/// [announcement] is the TV's announcement text (empty = none), written on
/// the TV or sent from a paired phone. [modeDesigns] are the designs ◂ ▸
/// go through now; [withAnnouncement] puts a new text (trimmed) on screen (a
/// running slideshow keeps going and jumps to its announcement slide), and
/// an empty one takes the announcement screen away, back to the default
/// times design. [slideshow]: the TV's slideshow (`SlideshowRules`).
/// [nightRest]: the TV rests at night, [morningRest] from an hour after
/// sunrise to an hour before dhuhr (`NightRestRules`); both off by default.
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
    this.quranMealScale = TextScaleEnum.p100,
    this.quranArabicScale = TextScaleEnum.p100,
    this.background = CharConstants.empty,
    this.quranVolume = ListeningRules.fullVolume,
    this.quranSpeed = ReadingSpeedEnum.normal,
    this.quranRepeat = RepeatModeEnum.all,
    this.quranRepeatTimes = ListeningRules.endless,
    this.quranRepeatGap = ListeningRules.noGap,
    this.quranRepeatSurah = ValueConstants.one,
    this.quranRepeatFrom = ValueConstants.one,
    this.quranRepeatTo = ValueConstants.one,
    this.announcement = CharConstants.empty,
    this.slideshow = SlideshowReadModel.off,
    this.nightRest = false,
    this.morningRest = false,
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
    quranPassage: ValueConstants.zero,
    quranSurah: ValueConstants.one,
    quranAyah: ValueConstants.one,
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
  final TextScaleEnum quranMealScale;
  final TextScaleEnum quranArabicScale;
  final String background;
  final double quranVolume;
  final ReadingSpeedEnum quranSpeed;
  final RepeatModeEnum quranRepeat;
  final int quranRepeatTimes;
  final int quranRepeatGap;
  final int quranRepeatSurah;
  final int quranRepeatFrom;
  final int quranRepeatTo;
  final String announcement;
  final SlideshowReadModel slideshow;
  final bool nightRest;
  final bool morningRest;

  bool get hasPhoto => background.isNotEmpty;

  FajrRuleEnum get fajrRule => fajrMode.fixed ?? fajrRemote;

  bool get wholeQuran => quranPassage < ValueConstants.zero;

  ScreenDesignEnum lastDesign({required bool quran}) =>
      quran ? quranDesign : timesDesign;

  bool get hasAnnouncement => announcement.isNotEmpty;

  List<ScreenDesignEnum> get modeDesigns =>
      SettingsRules.modeDesigns(design, announcement: hasAnnouncement);

  BoardSettingsReadModel withAnnouncement(String text) {
    final String kept = text.trim();
    if (kept.isNotEmpty && slideshow.on) {
      return copyWith(
        announcement: kept,
        slideshow: SlideshowRules.withAnnouncement(slideshow),
      );
    }
    if (kept.isNotEmpty) {
      return copyWith(announcement: kept)
          .withDesign(ScreenDesignEnum.announcement);
    }
    const ScreenDesignEnum back = ScreenDesignEnum.balanced;
    return copyWith(
      announcement: kept,
      design: design == ScreenDesignEnum.announcement ? back : design,
      timesDesign: timesDesign == ScreenDesignEnum.announcement
          ? back
          : timesDesign,
    );
  }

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
    TextScaleEnum? quranMealScale,
    TextScaleEnum? quranArabicScale,
    String? background,
    double? quranVolume,
    ReadingSpeedEnum? quranSpeed,
    RepeatModeEnum? quranRepeat,
    int? quranRepeatTimes,
    int? quranRepeatGap,
    int? quranRepeatSurah,
    int? quranRepeatFrom,
    int? quranRepeatTo,
    String? announcement,
    SlideshowReadModel? slideshow,
    bool? nightRest,
    bool? morningRest,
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
    quranMealScale: quranMealScale ?? this.quranMealScale,
    quranArabicScale: quranArabicScale ?? this.quranArabicScale,
    background: background ?? this.background,
    quranVolume: quranVolume ?? this.quranVolume,
    quranSpeed: quranSpeed ?? this.quranSpeed,
    quranRepeat: quranRepeat ?? this.quranRepeat,
    quranRepeatTimes: quranRepeatTimes ?? this.quranRepeatTimes,
    quranRepeatGap: quranRepeatGap ?? this.quranRepeatGap,
    quranRepeatSurah: quranRepeatSurah ?? this.quranRepeatSurah,
    quranRepeatFrom: quranRepeatFrom ?? this.quranRepeatFrom,
    quranRepeatTo: quranRepeatTo ?? this.quranRepeatTo,
    announcement: announcement ?? this.announcement,
    slideshow: slideshow ?? this.slideshow,
    nightRest: nightRest ?? this.nightRest,
    morningRest: morningRest ?? this.morningRest,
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
    quranMealScale,
    quranArabicScale,
    background,
    quranVolume,
    quranSpeed,
    quranRepeat,
    quranRepeatTimes,
    quranRepeatGap,
    quranRepeatSurah,
    quranRepeatFrom,
    quranRepeatTo,
    announcement,
    slideshow,
    nightRest,
    morningRest,
  ];
}
