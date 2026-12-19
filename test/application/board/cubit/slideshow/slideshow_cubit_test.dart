import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/application/board/cubit/slideshow/slideshow_cubit.dart';
import 'package:prayer_times_tv/application/settings/use_cases/read_settings_use_case.dart';
import 'package:prayer_times_tv/application/settings/use_cases/save_settings_use_case.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slide_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/slideshow_rules.dart';

class _Store implements SettingsRepositoryInterface {
  BoardSettingsReadModel s = BoardSettingsReadModel.defaults;
  int writes = 0;

  @override
  BoardSettingsReadModel read() => s;

  @override
  void write(BoardSettingsReadModel settings) {
    s = settings;
    writes++;
  }
}

void main() {
  late _Store store;
  late SlideshowCubit cubit;

  setUp(() {
    store = _Store();
    cubit = SlideshowCubit(
      ReadSettingsUseCase(store),
      SaveSettingsUseCase(store),
    )..open();
  });

  SlideshowEditState s() => cubit.state as SlideshowEditState;

  List<ScreenDesignEnum> order() =>
      s().show.slides.map((SlideReadModel x) => x.design).toList();

  test('moving stops at the ends; remove selects the neighbour', () {
    cubit
      ..add(ScreenDesignEnum.classic)
      ..add(ScreenDesignEnum.ayah)
      ..add(ScreenDesignEnum.hadith)
      ..move(1);
    expect(order().last, ScreenDesignEnum.hadith, reason: 'last stays last');
    cubit.select(0);
    cubit.move(-1);
    expect(order().first, ScreenDesignEnum.classic);
    cubit.move(1);
    expect(order(), <ScreenDesignEnum>[
      ScreenDesignEnum.ayah,
      ScreenDesignEnum.classic,
      ScreenDesignEnum.hadith,
    ]);
    expect(s().selected, 1);
    cubit.remove();
    expect(order(), <ScreenDesignEnum>[
      ScreenDesignEnum.ayah,
      ScreenDesignEnum.hadith,
    ]);
    expect(s().selected, 1);
    expect(store.writes, 0, reason: 'nothing is saved before save');
  });

  test('no more than the limit; save writes once', () {
    for (int i = 0; i < SlideshowRules.maxSlides + 3; i++) {
      cubit.add(ScreenDesignEnum.clock);
    }
    expect(s().show.slides.length, SlideshowRules.maxSlides);
    expect(s().full, isTrue);
    cubit.setSeconds(60);
    cubit.save();
    expect(store.writes, 1);
    expect(
      store.s.slideshow.on,
      isFalse,
      reason: 'adding slides never turns the show on (owner 2026-12-19)',
    );
    expect(store.s.slideshow.slides.last.seconds, 60);
    expect(s().saved, isTrue);
  });
}
