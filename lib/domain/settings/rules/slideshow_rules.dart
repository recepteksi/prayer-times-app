import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slide_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slideshow_read_model.dart';

/// The slideshow's choices and clock. [designs]: the screens a slide can be
/// (every times screen and the verse and hadith screens; the announcement
/// only while there is one; never a Quran screen: no sound by itself).
/// [seconds]: the durations offered (owner: chosen, never typed), at most
/// [maxSlides] slides. [playable]: the slides that can show now (an
/// announcement slide waits for a text, a weather slide for a forecast).
/// [hasWeather]: the show is on and has a weather slide. [total]: one round. [at]: the slide
/// on screen `elapsed` after the show began — no state and no timer of its
/// own: the board's one-second tick asks it. [toMap] / [fromMap]: its JSON
/// (`{on, slides: [{d, s}]}`); [fromMap] never fails, it drops what it does
/// not know. [withAnnouncement]: a running show gets an announcement slide
/// when it has none (the last one gives way when the show is full), so a
/// new announcement can show at once without stopping the show.
abstract final class SlideshowRules {
  static const List<int> seconds = <int>[5, 10, 15, 20, 30, 60];
  static const int defaultSeconds = 10;
  static const int maxSlides = 12;

  static List<ScreenDesignEnum> designs({
    required bool announcement,
  }) => <ScreenDesignEnum>[
    for (final ScreenDesignEnum d in ScreenDesignEnum.values)
      if (!d.isQuran && (announcement || d != ScreenDesignEnum.announcement)) d,
  ];

  static List<SlideReadModel> playable(
    SlideshowReadModel show, {
    required bool announcement,
    required bool weather,
  }) {
    if (!show.on) return const <SlideReadModel>[];
    final List<ScreenDesignEnum> ok = designs(announcement: announcement);
    return <SlideReadModel>[
      for (final SlideReadModel s in show.slides)
        if (ok.contains(s.design) &&
            (weather || s.design != ScreenDesignEnum.weather))
          s,
    ];
  }

  static bool hasWeather(SlideshowReadModel show) =>
      show.on &&
      show.slides.any(
        (SlideReadModel s) => s.design == ScreenDesignEnum.weather,
      );

  static SlideshowReadModel withAnnouncement(SlideshowReadModel show) {
    final bool has = show.slides.any(
      (SlideReadModel s) => s.design == ScreenDesignEnum.announcement,
    );
    if (!show.on || has) return show;
    const SlideReadModel slide = SlideReadModel(
      ScreenDesignEnum.announcement,
      defaultSeconds,
    );
    return SlideshowReadModel(
      on: true,
      slides: <SlideReadModel>[...show.slides.take(maxSlides - 1), slide],
    );
  }

  static Duration total(List<SlideReadModel> slides) => Duration(
    seconds: slides.fold(0, (int sum, SlideReadModel s) => sum + s.seconds),
  );

  static int at(List<SlideReadModel> slides, Duration elapsed) {
    final int round = total(slides).inSeconds;
    if (round <= 0) return 0;
    int left = elapsed.inSeconds % round;
    for (int i = 0; i < slides.length; i++) {
      if (left < slides[i].seconds) return i;
      left -= slides[i].seconds;
    }
    return 0;
  }

  static Duration startOf(List<SlideReadModel> slides, int index) =>
      total(slides.take(index.clamp(0, slides.length)).toList());

  static Map<String, Object?> toMap(SlideshowReadModel show) =>
      <String, Object?>{
        'on': show.on,
        'slides': <Map<String, Object?>>[
          for (final SlideReadModel s in show.slides)
            <String, Object?>{'d': s.design.name, 's': s.seconds},
        ],
      };

  static SlideshowReadModel fromMap(Object? json) {
    if (json is! Map) return SlideshowReadModel.off;
    final Object? list = json['slides'];
    final List<SlideReadModel> slides = <SlideReadModel>[
      if (list is List)
        for (final Object? e in list)
          if (_slide(e) case final SlideReadModel s) s,
    ];
    return SlideshowReadModel(
      on: json['on'] == true,
      slides: slides.take(maxSlides).toList(),
    );
  }

  static SlideReadModel? _slide(Object? e) {
    if (e is! Map) return null;
    final ScreenDesignEnum? d = ScreenDesignEnum.values
        .where((ScreenDesignEnum x) => x.name == e['d'] && !x.isQuran)
        .firstOrNull;
    final Object? s = e['s'];
    return d == null || s is! int || !seconds.contains(s)
        ? null
        : SlideReadModel(d, s);
  }
}
