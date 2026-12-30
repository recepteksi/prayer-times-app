import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/announcement/rules/announcement_rules.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/quran/enums/reading_speed_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_colors_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_map_rules.dart';

final BoardSettingsReadModel _s = BoardSettingsReadModel.defaults.copyWith(
  installId: 'abc123',
);

String _id() => 'new-id';

void main() {
  test('a snapshot survives the map unchanged', () {
    final BoardSettingsReadModel s = _s
        .withDesign(ScreenDesignEnum.quranBand)
        .copyWith(
          colors: BoardColorsEnum.values.last,
          quranReciter: 'altikulac',
          quranVolume: 0.4,
          quranSpeed: ReadingSpeedEnum.values.last,
          background: 'suleymaniye-gate',
          place: const PlaceEntity(
            diyanetId: 9904,
            district: 'VAN',
            province: 'VAN',
          ),
        )
        .withAnnouncement('Kermes')
        .copyWith(nightRest: true, morningRest: true);
    expect(SettingsMapRules.fromMap(SettingsMapRules.toMap(s), newId: _id), s);
  });

  test('an empty or broken map gives the defaults and a new install id', () {
    final BoardSettingsReadModel d = SettingsMapRules.fromMap(<String, Object?>{
      'design': 42,
      'colors': 'neon',
      'place': 'Van',
      'quranVolume': 'loud',
      'quranPassage': 1.5,
      'announcement': 7,
    }, newId: _id);
    expect(d, BoardSettingsReadModel.defaults.copyWith(installId: 'new-id'));
  });

  test('a settings file from before the night rest reads it as off', () {
    final Map<String, Object?> old = SettingsMapRules.toMap(_s)
      ..remove('nightRest');
    expect(SettingsMapRules.fromMap(old, newId: _id).nightRest, isFalse);
    final Map<String, Object?> v119 = SettingsMapRules.toMap(
      _s.copyWith(nightRest: true),
    )..remove('morningRest');
    final BoardSettingsReadModel read = SettingsMapRules.fromMap(
      v119,
      newId: _id,
    );
    expect(read.nightRest, isTrue, reason: '1.19 night rest stays night only');
    expect(read.morningRest, isFalse);
    expect(
      SettingsMapRules.merge(_s, <String, Object?>{
        'morningRest': true,
      }).morningRest,
      isTrue,
      reason: 'a phone switches it',
    );
    expect(
      SettingsMapRules.merge(_s, <String, Object?>{
        'nightRest': true,
      }).nightRest,
      isTrue,
      reason: 'a paired phone manages the TV\'s night rest from its remote screen; the phone\'s own menu never shows it',
    );
  });

  group('a phone change', () {
    test('changes what a phone may change', () {
      final BoardSettingsReadModel next = SettingsMapRules.merge(
        _s,
        <String, Object?>{
          'colors': BoardColorsEnum.values.last.name,
          'language': BoardLanguageEnum.en.name,
          'quranVolume': 0.5,
          'place': <String, Object?>{
            'id': 9904,
            'district': 'VAN',
            'province': 'VAN',
          },
        },
      );
      expect(next.colors, BoardColorsEnum.values.last);
      expect(next.language, BoardLanguageEnum.en);
      expect(next.quranVolume, 0.5);
      expect(next.place.diyanetId, 9904);
    });

    test('may move the TV abroad; the place keeps its clock and position', () {
      const PlaceEntity berlin = PlaceEntity(
        diyanetId: 11002,
        district: 'Berlin',
        province: 'Berlin',
        country: 'DE',
        zone: 'Europe/Berlin',
        latitude: 52.524,
        longitude: 13.411,
      );
      final Map<String, Object?> sent = SettingsMapRules.toMap(
        _s.copyWith(place: berlin),
      );
      final PlaceEntity got = SettingsMapRules.merge(_s, <String, Object?>{
        'place': jsonDecode(jsonEncode(sent['place'])),
      }).place;
      expect(got.label, 'Berlin / DE');
      expect(got.zone, 'Europe/Berlin');
      expect(got.latitude, 52.524);
      expect(got.longitude, 13.411);
      expect(SettingsMapRules.toMap(_s)['place'], <String, Object>{
        'id': 9545,
        'district': 'PENDİK',
        'province': 'İSTANBUL',
      }, reason: 'a Turkish place is saved as it always was');
    });

    test('cannot touch the install id or the fajr rule', () {
      final BoardSettingsReadModel next = SettingsMapRules.merge(
        _s,
        <String, Object?>{
          'installId': 'stolen',
          'fajrRemote': 'beforeSunrise',
          'locationAsked': true,
        },
      );
      expect(next, _s);
    });

    test('the reading is never shown before the TV checked it', () {
      final Map<String, Object?> patch = <String, Object?>{
        'quranPassage': -1,
        'quranSurah': 99,
        'quranAyah': 1,
      };
      expect(SettingsMapRules.plain(patch), isEmpty);
      expect(
        SettingsMapRules.merge(_s, patch).quranSurah,
        99,
        reason: 'a phone may choose it (owner 2026-12-20); the TV checks it',
      );
    });

    test('a value no settings file could hold falls back safely', () {
      final BoardSettingsReadModel next = SettingsMapRules.merge(
        _s,
        <String, Object?>{
          'quranVolume': 9.0,
          'quranRepeatTimes': 1000,
          'design': 'doesNotExist',
          'font': 3,
        },
      );
      expect(next.quranVolume, 1.0);
      expect(next.quranRepeatTimes, _s.quranRepeatTimes);
      expect(next.font, _s.font);
    });

    test('a design keeps each mode remembering its own', () {
      final BoardSettingsReadModel quran = SettingsMapRules.merge(
        _s,
        <String, Object?>{'design': ScreenDesignEnum.quranBand.name},
      );
      expect(
        (quran.design, quran.quranDesign, quran.timesDesign),
        (
          ScreenDesignEnum.quranBand,
          ScreenDesignEnum.quranBand,
          _s.timesDesign,
        ),
      );
    });

    test('an announcement with its screen, and removing it goes back', () {
      final BoardSettingsReadModel shown = SettingsMapRules.merge(
        _s,
        <String, Object?>{
          'announcement': 'Cuma sohbeti',
          'design': ScreenDesignEnum.announcement.name,
        },
      );
      expect(
        (shown.announcement, shown.design),
        ('Cuma sohbeti', ScreenDesignEnum.announcement),
      );
      final BoardSettingsReadModel gone = SettingsMapRules.merge(
        shown,
        <String, Object?>{'announcement': ''},
      );
      expect(gone.hasAnnouncement, isFalse);
      expect(gone.design, isNot(ScreenDesignEnum.announcement));
    });

    test(
      'a phone cannot pass the announcement limits or a path as a photo',
      () {
        final String long = List<String>.filled(20, 'satır').join('\n');
        final BoardSettingsReadModel got = SettingsMapRules.merge(
          _s,
          <String, Object?>{
            'announcement': long + 'x' * 2000,
            'background': '../../shared_prefs/settings',
          },
        );
        expect(
          got.announcement,
          AnnouncementRules.clean(long),
          reason: 'the TV cuts it as its own editor would',
        );
        expect(got.background, isEmpty, reason: 'only a plain photo id');
        expect(
          SettingsMapRules.merge(_s, <String, Object?>{
            'background': 'autumn-path',
          }).background,
          'autumn-path',
          reason: 'a saved id from the list still reads (rule 9)',
        );
      },
    );
  });

  test('plain keeps what the board can show at once, not what it fetches', () {
    final Map<String, Object?> patch = <String, Object?>{
      'colors': 'earth',
      'place': <String, Object?>{'id': 9541},
      'quranReciter': 'alafasy',
      'background': 'cami-13',
      'quranSurah': 36,
      'announcement': 'Cuma',
    };
    expect(SettingsMapRules.plain(patch), <String, Object?>{
      'colors': 'earth',
      'announcement': 'Cuma',
    });
    expect(
      SettingsMapRules.fetchedKeys.every(SettingsMapRules.phoneKeys.contains),
      isTrue,
      reason: 'only phone keys can need fetching',
    );
    expect(SettingsMapRules.plain(const <String, Object?>{}), isEmpty);
  });
}
