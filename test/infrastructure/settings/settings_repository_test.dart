import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';
import 'package:prayer_times_tv/domain/quran/enums/reading_speed_enum.dart';
import 'package:prayer_times_tv/domain/quran/enums/repeat_mode_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/fajr_mode_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/text_scale_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/times/enums/fajr_rule_enum.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_file_store.dart';
import 'package:prayer_times_tv/infrastructure/settings/repositories/settings_repository.dart';

/// A fresh repository over [dir], as after a power cycle.
BoardSettingsReadModel _read(Directory dir) =>
    SettingsRepository(AppStorage(files: PlatformFileStore.open(dir.path)))
        .read();

void _write(Directory dir, BoardSettingsReadModel s) =>
    SettingsRepository(AppStorage(files: PlatformFileStore.open(dir.path)))
        .write(s);

void main() {
  test('screen design and place are remembered across restarts', () {
    final Directory dir = Directory.systemTemp.createTempSync('settings');
    addTearDown(() => dir.deleteSync(recursive: true));
    expect(_read(dir).design, ScreenDesignEnum.balanced);
    _write(dir, _read(dir).withDesign(ScreenDesignEnum.clock));
    expect(_read(dir).design, ScreenDesignEnum.clock);
    expect(_read(dir).place, PlaceRules.home);
    const PlaceEntity van = PlaceEntity(
      diyanetId: 9904,
      district: 'VAN',
      province: 'VAN',
    );
    _write(dir, _read(dir).copyWith(place: van));
    final BoardSettingsReadModel back = _read(dir);
    expect(
      (back.place.diyanetId, back.place.label, back.design),
      (9904, 'Van', ScreenDesignEnum.clock),
    );
    final String id = back.installId;
    expect(id, isNotEmpty);
    expect(_read(dir).installId, id);
    expect(_read(dir).locationAsked, isFalse);
    _write(dir, _read(dir).copyWith(locationAsked: true));
    expect(_read(dir).locationAsked, isTrue, reason: 'a phone asks only once');
    File('${dir.path}/settings.json').writeAsStringSync('{broken');
    expect(_read(dir).design, ScreenDesignEnum.balanced);
  });

  test('settings written by older versions still load', () {
    final Directory dir = Directory.systemTemp.createTempSync('settings_old');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/settings.json').writeAsStringSync(
      '{"design":"verse","colors":"emerald","fajrMode":"summer",'
      '"place":{"id":9538,"district":"KARTAL","province":"İSTANBUL"}}',
    );
    final BoardSettingsReadModel s = _read(dir);
    expect(s.design, ScreenDesignEnum.verse);
    expect(s.fajrMode, FajrModeEnum.summer);
    expect(s.place.diyanetId, 9538);
  });

  test('morning prayer: mode remembered, auto follows the remote rule', () {
    final Directory dir = Directory.systemTemp.createTempSync('fajr');
    addTearDown(() => dir.deleteSync(recursive: true));
    final BoardSettingsReadModel fresh = _read(dir);
    expect(
      (fresh.fajrMode, fresh.fajrRule),
      (FajrModeEnum.auto, FajrRuleEnum.afterImsak),
    );
    _write(dir, fresh.copyWith(fajrRemote: FajrRuleEnum.fromRemote('summer')));
    expect(_read(dir).fajrRule, FajrRuleEnum.beforeSunrise);
    _write(dir, _read(dir).copyWith(fajrMode: FajrModeEnum.winter));
    expect(_read(dir).fajrRule, FajrRuleEnum.afterImsak);
    expect(FajrRuleEnum.fromRemote('spring'), isNull);
    const List<int> day = <int>[387, 477, 776, 922, 1065, 1149];
    expect(FajrRuleEnum.afterImsak.minutes(day), 417);
    expect(FajrRuleEnum.beforeSunrise.minutes(day), 447);
  });

  test('text sizes of 1.16.0 and older look the same as two own sizes', () {
    final Directory dir = Directory.systemTemp.createTempSync('settings_size');
    addTearDown(() => dir.deleteSync(recursive: true));
    File(
      '${dir.path}/settings.json',
    ).writeAsStringSync('{"quranTextScale":"p150","quranArabicScale":"p80"}');
    final BoardSettingsReadModel s = _read(dir);
    expect(
      (s.quranMealScale, s.quranArabicScale),
      (TextScaleEnum.p150, TextScaleEnum.p115),
    );
    _write(dir, s.copyWith(quranMealScale: TextScaleEnum.p80));
    expect(_read(dir).quranArabicScale, TextScaleEnum.p115);
  });

  test('listening: older files read on without end at full volume; the '
      'choices are kept; unknown values fall back', () {
    final Directory dir = Directory.systemTemp.createTempSync('settings_ear');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/settings.json').writeAsStringSync('{"design":"verse"}');
    final BoardSettingsReadModel old = _read(dir);
    expect(
      (old.quranVolume, old.quranSpeed, old.quranRepeat, old.quranRepeatTimes),
      (1.0, ReadingSpeedEnum.normal, RepeatModeEnum.all, 0),
    );
    _write(
      dir,
      old.copyWith(
        quranVolume: .5,
        quranSpeed: ReadingSpeedEnum.slow,
        quranRepeat: RepeatModeEnum.range,
        quranRepeatTimes: 3,
        quranRepeatGap: 5,
        quranRepeatSurah: 2,
        quranRepeatFrom: 255,
        quranRepeatTo: 257,
      ),
    );
    final BoardSettingsReadModel s = _read(dir);
    expect(
      (
        s.quranVolume,
        s.quranSpeed,
        s.quranRepeat,
        s.quranRepeatTimes,
        s.quranRepeatGap,
        s.quranRepeatSurah,
        s.quranRepeatFrom,
        s.quranRepeatTo,
      ),
      (.5, ReadingSpeedEnum.slow, RepeatModeEnum.range, 3, 5, 2, 255, 257),
    );
    File('${dir.path}/settings.json').writeAsStringSync(
      '{"quranVolume":7,"quranSpeed":"warp","quranRepeat":"some",'
      '"quranRepeatTimes":4,"quranRepeatGap":-1}',
    );
    final BoardSettingsReadModel bad = _read(dir);
    expect(
      (
        bad.quranVolume,
        bad.quranSpeed,
        bad.quranRepeat,
        bad.quranRepeatTimes,
        bad.quranRepeatGap,
      ),
      (1.0, ReadingSpeedEnum.normal, RepeatModeEnum.all, 0, 0),
    );
  });

  test('the announcement and phone link survive a restart', () {
    final Directory dir = Directory.systemTemp.createTempSync('settings_ann');
    addTearDown(() => dir.deleteSync(recursive: true));
    expect(_read(dir).hasAnnouncement, isFalse);
    _write(
      dir,
      _read(dir)
          .withAnnouncement('Kermes')
          .copyWith(
            announceCode: 'ABCDE23456',
            announceRev: 3,
            announcePending: true,
          ),
    );
    final BoardSettingsReadModel back = _read(dir);
    expect(
      (
        back.announcement,
        back.design,
        back.announceCode,
        back.announceRev,
        back.announcePending,
      ),
      ('Kermes', ScreenDesignEnum.announcement, 'ABCDE23456', 3, true),
    );
    File('${dir.path}/settings.json').writeAsStringSync(
      '{"design":"announcement","designTimes":"announcement"}',
    );
    expect(
      (_read(dir).design, _read(dir).timesDesign),
      (ScreenDesignEnum.balanced, ScreenDesignEnum.balanced),
      reason: 'the announcement screen without a text falls back',
    );
  });
}
