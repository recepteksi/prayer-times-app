import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_repository.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/daily/interfaces/daily_repository_interface.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_entry_read_model.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_passage_read_model.dart';

/// The daily content bundled in the APK (assets/data/daily.json, ~0.3 MB).
/// The entry is the day of the year, so a date shows the same text every
/// year. A missing asset leaves it empty and the designs hide the cards.
@LazySingleton(as: DailyRepositoryInterface)
class DailyRepository extends BaseRepository
    implements DailyRepositoryInterface {
  List<DailyEntryReadModel> _entries = const <DailyEntryReadModel>[];

  @override
  int get length => _entries.length;

  @override
  Future<void> load() async =>
      _entries = await guardOr(_read, const <DailyEntryReadModel>[]);

  Future<List<DailyEntryReadModel>> _read() async {
    final Map<Object?, Object?> data = jsonDecode(
      await rootBundle.loadString('assets/data/daily.json'),
    ) as Map<Object?, Object?>;
    return <DailyEntryReadModel>[
      for (final Object? e in data['days']! as List<Object?>)
        if (e case final Map<Object?, Object?> day) _entry(day),
    ];
  }

  static DailyEntryReadModel _entry(Map<Object?, Object?> j) {
    DailyPassageReadModel? passage(String key) => switch (j[key]) {
      final Map<Object?, Object?> p => DailyPassageReadModel(
        arabic: p['ar'] as String?,
        text: p['tr']! as String,
        reference: p['ref'] as String? ?? CharConstants.empty,
      ),
      _ => null,
    };
    return DailyEntryReadModel(
      day: j['n']! as int,
      title: j['title']! as String,
      verse: passage('verse'),
      hadith: passage('hadith'),
      prayer: passage('dua'),
    );
  }

  @override
  DailyEntryReadModel? forDate(DateTime date) {
    if (_entries.isEmpty) return null;
    final int dayOfYear = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(date.year)).inDays;
    return _entries[dayOfYear % _entries.length];
  }
}
