import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/quran/enums/reading_speed_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/repeat_mode_enum.dart';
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

  /// The reading reaches [ayah] of queue entry [i].
  void reach(int i, int ayah) {
    rangeIndex.value = i;
    position.value = ReadingPosition(queue[i].surah, ayah);
  }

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late SettingsRepository settings;
  late _RecordingPlayer player;

  /// The app opened on the saved settings, as after a power cut.
  Future<QuranSessionService> open() async {
    settings = SettingsRepository(
      AppStorage(files: PlatformFileStore.open(dir.path)),
    );
    final AudioCatalog catalog = AudioCatalog.parse(
      QuranSessionService.audioDir,
      File('${QuranSessionService.audioDir}/index.json').readAsStringSync(),
    );
    return QuranSessionService(
      settings,
      await QuranText.load(meals: quranMeals),
      catalog,
      null,
      () async => true,
      player: player = _RecordingPlayer(catalog),
    );
  }

  setUp(() => dir = Directory.systemTemp.createTempSync('quran_session'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('after a power cut the reading goes on from the ayah reached', () async {
    QuranSessionService session = await open();
    session.chooseWhole(2, ayah: 1);
    await session.start(paused: false);
    player.reach(4, 3);
    session = await open();
    await session.start(paused: true);
    expect(player.queue[4], const AyahRange(5, 3, 120));
    expect(player.position.value?.surah, 5);
    expect(player.position.value?.ayah, 3);
  });

  test(
    'back from there ayah by ayah, or to the start of the surah; a surah left '
    'is whole again',
    () async {
      final QuranSessionService session = await open();
      session.chooseWhole(2, ayah: 100);
      await session.start(paused: false);
      await session.previousAyah();
      expect(player.position.value?.ayah, 99);
      expect(settings.read().quranAyah, 99);
      await session.restart();
      expect(player.position.value?.ayah, 1);
      session.chooseWhole(2, ayah: 100);
      await session.start(paused: false);
      player.reach(2, 1);
      expect(player.queue[1], const AyahRange(2, 1, 286));
    },
  );

  test(
    'a passage goes on from the ayah reached; chosen again, from its start',
    () async {
      QuranSessionService session = await open();
      session.chooseReciter('bicer');
      final int i = session.passages.indexWhere(
        (Passage p) => p.ranges.length == 2,
      );
      final AyahRange second = session.passages[i].ranges[1];
      session.choosePassage(i);
      await session.start(paused: false);
      player.reach(1, second.from + 1);
      session = await open();
      await session.start(paused: true);
      expect(settings.read().quranPassage, i);
      expect(player.rangeIndex.value, 1);
      expect(player.position.value?.ayah, second.from + 1);
      session.choosePassage(i);
      await session.start(paused: false);
      expect(player.queue.take(2), session.passages[i].ranges);
    },
  );

  test('a choice is not overwritten by the old reading still moving', () async {
    final QuranSessionService session = await open();
    await session.start(paused: false);
    session.chooseWhole(18, ayah: 10);
    player.reach(0, 3);
    final BoardSettingsReadModel s = settings.read();
    expect((s.quranSurah, s.quranAyah), (18, 10));
  });

  test('listening: the saved volume, speed and repeater reach the player; a '
      'reading inside the saved range starts at its first ayah', () async {
    final QuranSessionService session = await open();
    settings.write(
      settings.read().copyWith(
        quranVolume: .5,
        quranSpeed: ReadingSpeedEnum.fast,
        quranRepeat: RepeatModeEnum.range,
        quranRepeatTimes: 3,
        quranRepeatGap: 2,
        quranRepeatSurah: 2,
        quranRepeatFrom: 255,
        quranRepeatTo: 257,
      ),
    );
    session.chooseWhole(2, ayah: 256);
    await session.start(paused: false);
    expect((player.volume.value, player.speed.value), (.5, 1.5));
    expect(
      player.repeat.value,
      const QuranRepeat(
        QuranRepeatMode.range,
        surah: 2,
        from: 255,
        to: 257,
        times: 3,
        gapMs: 2000,
      ),
    );
    expect(player.position.value?.ayah, 255);
  });

  test('a range set before where the reading started puts those ayahs back '
      'and goes there', () async {
    final QuranSessionService session = await open();
    session.chooseWhole(2, ayah: 256);
    await session.start(paused: false);
    expect(player.queue[1], const AyahRange(2, 256, 286));
    settings.write(
      settings.read().copyWith(
        quranRepeat: RepeatModeEnum.range,
        quranRepeatSurah: 2,
        quranRepeatFrom: 250,
        quranRepeatTo: 252,
      ),
    );
    session.applyListening();
    await Future<void>.delayed(Duration.zero);
    expect(player.queue[1], const AyahRange(2, 250, 286));
    expect(player.position.value?.ayah, 250);
  });
}
