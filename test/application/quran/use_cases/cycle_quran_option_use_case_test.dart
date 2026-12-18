import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/application/quran/use_cases/control_quran_use_case.dart';
import 'package:prayer_times_tv/application/quran/use_cases/cycle_quran_option_use_case.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_control_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/quran_option_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/reading_speed_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/repeat_mode_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/text_scale_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_file_store.dart';
import 'package:prayer_times_tv/infrastructure/quran/services/quran_session_service.dart';
import 'package:prayer_times_tv/infrastructure/settings/repositories/settings_repository.dart';
import 'package:quran_meals/quran_meals.dart';
import 'package:quran_sync/quran_sync.dart';

/// Records what would be played instead of playing it.
class _RecordingPlayer extends QuranPlayer {
  _RecordingPlayer(super.catalog);

  List<AyahRange> queue = const <AyahRange>[];

  void reach(int i, int ayah) {
    rangeIndex.value = i;
    position.value = ReadingPosition(queue[i].surah, ayah);
  }

  @override
  AyahRange? get currentRange => isActive ? queue[rangeIndex.value] : null;

  @override
  Future<void> play(
    List<AyahRange> queue, {
    required String reciterId,
    int start = 0,
    bool loop = true,
    bool paused = false,
  }) async {
    this.queue = queue;
    reach(start, queue[start].from);
  }

  @override
  Future<void> jumpTo(int i) async => reach(i, queue[i].from);
}

/// The Kur'an menu's rows, one OK each: listening as in the Quran app.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late SettingsRepository settings;
  late _RecordingPlayer player;
  late QuranSessionService session;
  late CycleQuranOptionUseCase cycle;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('quran_option');
    settings = SettingsRepository(
      AppStorage(files: PlatformFileStore.open(dir.path)),
    );
    final AudioCatalog catalog = AudioCatalog.parse(
      QuranSessionService.audioDir,
      File('${QuranSessionService.audioDir}/index.json').readAsStringSync(),
    );
    session = QuranSessionService(
      settings,
      await QuranText.load(meals: quranMeals),
      catalog,
      null,
      () async => true,
      player: player = _RecordingPlayer(catalog),
    );
    cycle = CycleQuranOptionUseCase(session, settings);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('volume, speed, counts and silences step round and are kept', () {
    expect(
      <double>[
        for (int i = 0; i < 4; i++) cycle(QuranOptionEnum.volume).quranVolume,
      ],
      <double>[.75, .5, .25, 1],
    );
    expect(player.volume.value, 1);
    settings.write(settings.read().copyWith(quranVolume: .9));
    expect(cycle(QuranOptionEnum.volume).quranVolume, .75);
    expect(cycle(QuranOptionEnum.speed).quranSpeed, ReadingSpeedEnum.brisk);
    expect(player.speed.value, 1.25);
    expect(cycle(QuranOptionEnum.repeatTimes).quranRepeatTimes, 2);
    expect(cycle(QuranOptionEnum.repeatGap).quranRepeatGap, 2);
    expect(cycle(QuranOptionEnum.mealSize).quranMealScale, TextScaleEnum.p115);
    expect(
      cycle(QuranOptionEnum.arabicSize).quranArabicScale,
      TextScaleEnum.p115,
    );
    expect(settings.read().quranSpeed, ReadingSpeedEnum.brisk);
  });

  test(
    'repeat: all → off → each ayah → a range from the ayah being read, '
    'two more, longer by one up to the end of the surah, then one again',
    () async {
      session.chooseWhole(2, ayah: 100);
      await session.start(paused: false);
      expect(cycle(QuranOptionEnum.repeat).quranRepeat, RepeatModeEnum.off);
      expect(player.repeat.value?.mode, QuranRepeatMode.off);
      expect(cycle(QuranOptionEnum.repeat).quranRepeat, RepeatModeEnum.ayah);
      player.reach(1, 120);
      final BoardSettingsReadModel range = cycle(QuranOptionEnum.repeat);
      expect(
        (
          range.quranRepeat,
          range.quranRepeatSurah,
          range.quranRepeatFrom,
          range.quranRepeatTo,
        ),
        (RepeatModeEnum.range, 2, 120, 122),
      );
      expect(cycle(QuranOptionEnum.rangeEnd).quranRepeatTo, 123);
      expect(player.repeat.value?.to, 123);
      player.reach(1, 285);
      final BoardSettingsReadModel here = cycle(QuranOptionEnum.rangeHere);
      expect((here.quranRepeatFrom, here.quranRepeatTo), (285, 286));
      expect(cycle(QuranOptionEnum.rangeEnd).quranRepeatTo, 285);
      expect(cycle(QuranOptionEnum.repeat).quranRepeat, RepeatModeEnum.all);
    },
  );

  test('the bar and the remote keep the volume they set', () async {
    session.chooseWhole(1, ayah: 1);
    await session.start(paused: false);
    final ControlQuranUseCase control = ControlQuranUseCase(session, settings);
    await control(QuranControlEnum.volumeDown);
    await control(QuranControlEnum.volumeDown);
    expect(settings.read().quranVolume, closeTo(.8, .001));
  });
}
