import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slide_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slideshow_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_map_rules.dart';
import 'package:prayer_times_tv/domain/settings/rules/slideshow_rules.dart';

void main() {
  const List<SlideReadModel> slides = <SlideReadModel>[
    SlideReadModel(ScreenDesignEnum.classic, 10),
    SlideReadModel(ScreenDesignEnum.ayah, 5),
    SlideReadModel(ScreenDesignEnum.announcement, 15),
  ];
  const SlideshowReadModel show = SlideshowReadModel(on: true, slides: slides);

  test('each slide shows for its own seconds, round and round', () {
    int at(int s) => SlideshowRules.at(slides, Duration(seconds: s));
    expect(
      <int>[at(0), at(9), at(10), at(14), at(15), at(29)],
      <int>[0, 0, 1, 1, 2, 2],
    );
    expect(at(30), 0, reason: 'one round is 30 s');
    expect(at(45), 2);
    expect(SlideshowRules.total(slides), const Duration(seconds: 30));
    expect(SlideshowRules.startOf(slides, 2), const Duration(seconds: 15));
  });

  test('an announcement slide waits for a text; off shows nothing', () {
    expect(
      SlideshowRules.playable(show, announcement: true, weather: true),
      slides,
    );
    expect(
      SlideshowRules.playable(
        show,
        announcement: false,
        weather: true,
      ).map((s) => s.design),
      <ScreenDesignEnum>[ScreenDesignEnum.classic, ScreenDesignEnum.ayah],
    );
    expect(
      SlideshowRules.playable(
        SlideshowReadModel.off,
        announcement: true,
        weather: true,
      ),
      isEmpty,
    );
  });

  test('a weather slide waits for a forecast and is never a chosen screen', () {
    const SlideshowReadModel w = SlideshowReadModel(
      on: true,
      slides: <SlideReadModel>[
        SlideReadModel(ScreenDesignEnum.classic, 10),
        SlideReadModel(ScreenDesignEnum.weather, 10),
      ],
    );
    List<ScreenDesignEnum> played({required bool weather}) =>
        <ScreenDesignEnum>[
          for (final SlideReadModel s in SlideshowRules.playable(
            w,
            announcement: false,
            weather: weather,
          ))
            s.design,
        ];
    expect(played(weather: true), <ScreenDesignEnum>[
      ScreenDesignEnum.classic,
      ScreenDesignEnum.weather,
    ]);
    expect(played(weather: false), <ScreenDesignEnum>[
      ScreenDesignEnum.classic,
    ]);
    expect(SlideshowRules.hasWeather(w), isTrue);
    expect(SlideshowRules.hasWeather(show), isFalse);
    expect(
      SlideshowRules.hasWeather(SlideshowReadModel(slides: w.slides)),
      isFalse,
      reason: 'a show that is off asks for no forecast',
    );
    expect(
      SlideshowRules.designs(announcement: false),
      contains(ScreenDesignEnum.weather),
    );
    expect(
      BoardSettingsReadModel.defaults.modeDesigns,
      isNot(contains(ScreenDesignEnum.weather)),
      reason: '◂ ▸ never reach a screen that needs the internet',
    );
    final BoardSettingsReadModel saved = SettingsMapRules.fromMap(
      <String, Object?>{'design': ScreenDesignEnum.weather.name},
      newId: () => 'x',
    );
    expect(saved.design, BoardSettingsReadModel.defaults.design);
  });

  test('a slide is never a Quran screen', () {
    final List<ScreenDesignEnum> d = SlideshowRules.designs(announcement: true);
    expect(d.where((ScreenDesignEnum x) => x.isQuran), isEmpty);
    expect(
      d,
      containsAll(<ScreenDesignEnum>[
        ScreenDesignEnum.ayah,
        ScreenDesignEnum.hadith,
        ScreenDesignEnum.announcement,
      ]),
    );
    expect(
      SlideshowRules.designs(announcement: false),
      isNot(contains(ScreenDesignEnum.announcement)),
    );
  });

  test(
    'the slideshow survives settings.json and drops what it does not know',
    () {
      final BoardSettingsReadModel s = BoardSettingsReadModel.defaults.copyWith(
        slideshow: show,
      );
      final Map<String, Object?> map = SettingsMapRules.toMap(s);
      expect(SettingsMapRules.fromMap(map, newId: () => 'x').slideshow, show);
      expect(
        SlideshowRules.fromMap(<String, Object?>{
          'on': true,
          'slides': <Object?>[
            <String, Object?>{'d': 'quranSide', 's': 10},
            <String, Object?>{'d': 'gone', 's': 10},
            <String, Object?>{'d': 'hadith', 's': 7},
            <String, Object?>{'d': 'hadith', 's': 20},
            'junk',
          ],
        }),
        const SlideshowReadModel(
          on: true,
          slides: <SlideReadModel>[SlideReadModel(ScreenDesignEnum.hadith, 20)],
        ),
      );
    },
  );

  test('a settings.json from before the slideshow keeps it off', () {
    final Map<String, Object?> old = SettingsMapRules.toMap(
      BoardSettingsReadModel.defaults,
    )..remove('slideshow');
    expect(
      SettingsMapRules.fromMap(old, newId: () => 'x').slideshow,
      SlideshowReadModel.off,
    );
  });

  test('a paired phone can send the slideshow', () {
    final BoardSettingsReadModel next = SettingsMapRules.merge(
      BoardSettingsReadModel.defaults,
      <String, Object?>{'slideshow': SlideshowRules.toMap(show)},
    );
    expect(next.slideshow, show);
  });
}
