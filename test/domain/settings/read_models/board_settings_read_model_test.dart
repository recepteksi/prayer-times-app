import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slide_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slideshow_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/slideshow_rules.dart';

void main() {
  const BoardSettingsReadModel d = BoardSettingsReadModel.defaults;

  test('◂ ▸ reach the announcement screen only while there is one', () {
    expect(d.modeDesigns, isNot(contains(ScreenDesignEnum.announcement)));
    final BoardSettingsReadModel withText = d.withAnnouncement('Kermes');
    expect(withText.modeDesigns, contains(ScreenDesignEnum.announcement));
    expect(
      withText.withDesign(ScreenDesignEnum.quranSide).modeDesigns,
      <ScreenDesignEnum>[
        ScreenDesignEnum.quranSide,
        ScreenDesignEnum.quranBand,
      ],
      reason: 'the announcement belongs to the times mode',
    );
  });

  test('a new announcement goes on screen, removing it goes back', () {
    final BoardSettingsReadModel shown = d
        .withDesign(ScreenDesignEnum.clock)
        .withAnnouncement('  Cuma sohbeti  ');
    expect(shown.announcement, 'Cuma sohbeti');
    expect(shown.design, ScreenDesignEnum.announcement);
    expect(shown.timesDesign, ScreenDesignEnum.announcement);
    final BoardSettingsReadModel gone = shown.withAnnouncement('   ');
    expect(gone.hasAnnouncement, isFalse);
    expect(gone.design, d.timesDesign);
    expect(gone.timesDesign, d.timesDesign);
    final BoardSettingsReadModel quran = shown
        .withDesign(ScreenDesignEnum.quranBand)
        .withAnnouncement('');
    expect(
      quran.design,
      ScreenDesignEnum.quranBand,
      reason: 'removing it elsewhere leaves the screen alone',
    );
    expect(quran.timesDesign, d.timesDesign);
  });

  test('during a slideshow a new announcement joins the show', () {
    const SlideshowReadModel show = SlideshowReadModel(
      on: true,
      slides: <SlideReadModel>[SlideReadModel(ScreenDesignEnum.ayah, 5)],
    );
    final BoardSettingsReadModel s = d
        .copyWith(slideshow: show)
        .withAnnouncement('Kermes');
    expect(s.design, d.design, reason: 'the show goes on');
    expect(s.slideshow.slides.last.design, ScreenDesignEnum.announcement);
    expect(
      s.withAnnouncement('Cuma').slideshow,
      s.slideshow,
      reason: 'one announcement slide only',
    );
    final SlideshowReadModel full = SlideshowReadModel(
      on: true,
      slides: List<SlideReadModel>.filled(
        SlideshowRules.maxSlides,
        const SlideReadModel(ScreenDesignEnum.clock, 5),
      ),
    );
    final List<SlideReadModel> slides = SlideshowRules.withAnnouncement(full)
        .slides;
    expect(slides.length, SlideshowRules.maxSlides);
    expect(slides.last.design, ScreenDesignEnum.announcement);
    expect(
      SlideshowRules.withAnnouncement(SlideshowReadModel.off),
      SlideshowReadModel.off,
      reason: 'a stopped show is left alone',
    );
  });
}
