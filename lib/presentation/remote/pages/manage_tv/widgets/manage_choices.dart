import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/remote/cubit/manage_tv/manage_tv_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/domain/quran/enums/reading_speed_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/quran/rules/listening_rules.dart';
import 'package:prayer_times_tv/domain/quran/rules/quran_rules.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_colors_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_font_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/fajr_mode_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_margin_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/board_colors_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/board_font_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/board_language_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/fajr_mode_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/quran/reading_speed_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/screen_design_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/screen_margin_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/string_lists.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/choice_sheet.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/photo_sheet.dart';
import 'package:quran_sync/quran_sync.dart';

/// The rows of the manage screen and what each one asks: every row is its
/// text (the TV's current value) and a tap that opens the choices, then hands
/// the TV's settings with the choice made to [send]. Place asks the province,
/// then the district; lists that need the internet show nothing without it.
class ManageChoices {
  ManageChoices(this._context, this._cubit, this._s, this.send);

  final BuildContext _context;
  final ManageTvCubit _cubit;
  final BoardSettingsReadModel _s;
  final ValueChanged<BoardSettingsReadModel> send;

  Future<void> _ask<T>(
    String title,
    List<(String, T)> choices,
    T current,
    BoardSettingsReadModel Function(T) apply,
  ) async {
    final T? picked = await ChoiceSheet.pick<T>(
      _context,
      title: title,
      choices: choices,
      current: current,
    );
    if (picked != null && picked != current) send(apply(picked));
  }

  List<(String, VoidCallback)> get look => <(String, VoidCallback)>[
    _row(
      strings.screenDesign(screenDesignCopy(_s.design)),
      <(String, ScreenDesignEnum)>[
        for (final ScreenDesignEnum d in ScreenDesignEnum.values)
          (screenDesignCopy(d), d),
      ],
      _s.design,
      _s.withDesign,
    ),
    _row(
      strings.colorTheme(boardColorsCopy(_s.colors)),
      <(String, BoardColorsEnum)>[
        for (final BoardColorsEnum c in BoardColorsEnum.values)
          (boardColorsCopy(c), c),
      ],
      _s.colors,
      (BoardColorsEnum c) => _s.copyWith(colors: c),
    ),
    _row(
      strings.font(boardFontCopy(_s.font)),
      <(String, BoardFontEnum)>[
        for (final BoardFontEnum f in BoardFontEnum.values)
          (boardFontCopy(f), f),
      ],
      _s.font,
      (BoardFontEnum f) => _s.copyWith(font: f),
    ),
    _row(
      strings.screenMargin(screenMarginCopy(_s.margin)),
      <(String, ScreenMarginEnum)>[
        for (final ScreenMarginEnum m in ScreenMarginEnum.values)
          (screenMarginCopy(m), m),
      ],
      _s.margin,
      (ScreenMarginEnum m) => _s.copyWith(margin: m),
    ),
    (
      strings.background(
        _s.hasPhoto ? strings.backgroundPhoto : strings.backgroundSky,
      ),
      _background,
    ),
  ];

  List<(String, VoidCallback)> get prayer => <(String, VoidCallback)>[
    (strings.location(_s.place.label), _place),
    _row(
      fajrModeCopy(_s),
      <(String, FajrModeEnum)>[
        for (final FajrModeEnum m in FajrModeEnum.values)
          (fajrModeCopy(_s.copyWith(fajrMode: m)), m),
      ],
      _s.fajrMode,
      (FajrModeEnum m) => _s.copyWith(fajrMode: m),
    ),
  ];

  List<(String, VoidCallback)> get general => <(String, VoidCallback)>[
    _row(
      strings.language(boardLanguageCopy(_s.language)),
      <(String, BoardLanguageEnum)>[
        for (final BoardLanguageEnum l in BoardLanguageEnum.values)
          (boardLanguageCopy(l), l),
      ],
      _s.language,
      (BoardLanguageEnum l) => _s.copyWith(language: l),
    ),
    (
      strings.nightRest(strings.onOff(value: _s.nightRest)),
      () => send(_s.copyWith(nightRest: !_s.nightRest)),
    ),
    (
      strings.morningRest(strings.onOff(value: _s.morningRest)),
      () => send(_s.copyWith(morningRest: !_s.morningRest)),
    ),
  ];

  List<(String, VoidCallback)> get quran {
    final List<Reciter> reciters =
        _cubit.quran?.catalog.reciters ?? const <Reciter>[];
    final QuranLang lang = _s.language == BoardLanguageEnum.tr
        ? QuranLang.tr
        : QuranLang.en;
    final String reciter =
        reciters
            .where((Reciter r) => r.id == _s.quranReciter)
            .firstOrNull
            ?.name(lang) ??
        reciters.firstOrNull?.name(lang) ??
        strings.tvUnnamed;
    final bool reading = _s.design.isQuran;
    return <(String, VoidCallback)>[
      (
        reading ? strings.quranStopOnTv : strings.quranStartOnTv,
        () => send(_s.withDesign(_s.lastDesign(quran: !reading))),
      ),
      ?_reading(lang),
      if (reciters.isNotEmpty)
        _row(
          strings.quranReciter(reciter),
          <(String, String)>[
            for (final Reciter r in reciters) (r.name(lang), r.id),
          ],
          _s.quranReciter ?? reciters.first.id,
          (String id) => _s.copyWith(quranReciter: id),
        ),
      _row(
        strings.quranVolume(ListeningRules.volumePercent(_s.quranVolume)),
        <(String, double)>[
          for (final double v in ListeningRules.volumes)
            (strings.quranVolume(ListeningRules.volumePercent(v)), v),
        ],
        _s.quranVolume,
        (double v) => _s.copyWith(quranVolume: v),
      ),
      _row(
        strings.quranSpeed(readingSpeedCopy(_s.quranSpeed)),
        <(String, ReadingSpeedEnum)>[
          for (final ReadingSpeedEnum r in ReadingSpeedEnum.values)
            (readingSpeedCopy(r), r),
        ],
        _s.quranSpeed,
        (ReadingSpeedEnum r) => _s.copyWith(quranSpeed: r),
      ),
    ];
  }

  (String, VoidCallback)? _reading(QuranLang lang) {
    final QuranSessionInterface? q = _cubit.quran;
    if (q == null) return null;
    final List<Passage> passages = QuranRules.passagesOf(
      q.catalog,
      _s.quranReciter,
    );
    final bool whole = _s.wholeQuran || passages.isEmpty;
    final int surah = _s.quranSurah.clamp(
      ValueConstants.one,
      q.text.surahs.length,
    );
    final int current = whole
        ? passages.length + surah - ValueConstants.one
        : _s.quranPassage.clamp(
            ValueConstants.zero,
            passages.length - ValueConstants.one,
          );
    return _row(
      strings.quranReading(
        whole
            ? strings.quranWhole(q.surahName(surah))
            : q.passageLabel(passages[current]),
      ),
      <(String, int)>[
        for (final (int i, Passage p) in passages.indexed)
          (q.passageLabel(p), i),
        for (final SurahInfo s in q.text.surahs)
          (
            '${strings.quranSurahs} · ${s.number}. ${s.name(lang)}',
            passages.length + s.number - ValueConstants.one,
          ),
      ],
      current,
      (int i) {
        final BoardSettingsReadModel quran = _s.withDesign(
          _s.lastDesign(quran: true),
        );
        if (i >= passages.length) {
          return quran.copyWith(
            quranPassage: -ValueConstants.one,
            quranSurah: i - passages.length + ValueConstants.one,
            quranAyah: ValueConstants.one,
          );
        }
        final AyahRange first = passages[i].ranges.first;
        return quran.copyWith(
          quranPassage: i,
          quranSurah: first.surah,
          quranAyah: first.from,
        );
      },
    );
  }

  (String, VoidCallback) _row<T>(
    String label,
    List<(String, T)> choices,
    T current,
    BoardSettingsReadModel Function(T) apply,
  ) => (label, () => _ask<T>(label, choices, current, apply));

  Future<void> _place() async {
    final List<ProvinceEntity> provinces = (await _cubit.provinces()).fold(
      (_) => const <ProvinceEntity>[],
      (List<ProvinceEntity> all) => all,
    );
    if (!_context.mounted) return;
    final ProvinceEntity? province = await ChoiceSheet.pick<ProvinceEntity>(
      _context,
      title: strings.location(_s.place.label),
      choices: <(String, ProvinceEntity)>[
        for (final ProvinceEntity p in provinces) (p.name, p),
      ],
    );
    if (province == null) return;
    final List<PlaceEntity> places = (await _cubit.districts(province))
        .fold((_) => const <PlaceEntity>[], (List<PlaceEntity> all) => all);
    if (!_context.mounted) return;
    await _ask<PlaceEntity>(
      province.name,
      <(String, PlaceEntity)>[for (final PlaceEntity p in places) (p.label, p)],
      _s.place,
      (PlaceEntity p) => _s.copyWith(place: p),
    );
  }

  Future<void> _background() async {
    final List<BackgroundOptionReadModel> all = await _cubit.backgrounds();
    if (!_context.mounted) return;
    final String? id = await PhotoSheet.pick(
      _context,
      options: all,
      current: _s.background,
      preview: _cubit.preview,
      english: _s.language == BoardLanguageEnum.en,
    );
    if (id != null && id != _s.background) {
      send(_s.copyWith(background: id));
    }
  }
}
