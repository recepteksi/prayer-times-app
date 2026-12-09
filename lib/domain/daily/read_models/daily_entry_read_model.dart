import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_passage_read_model.dart';

/// One day's content from Diyanet's "Din Görevlisi ile 365 Gün": the [day]
/// number, its [title], and the [verse], [hadith] and [prayer] of the day.
///
/// [english] is the English board's entry: [verse] in English, the hadith
/// and prayer left out (they exist in Turkish only).
final class DailyEntryReadModel extends BaseReadModel {
  const DailyEntryReadModel({
    required this.day,
    required this.title,
    this.verse,
    this.hadith,
    this.prayer,
  });

  final int day;
  final String title;
  final DailyPassageReadModel? verse;
  final DailyPassageReadModel? hadith;
  final DailyPassageReadModel? prayer;

  DailyEntryReadModel english(DailyPassageReadModel? verse) =>
      DailyEntryReadModel(day: day, title: title, verse: verse);

  @override
  List<Object?> get props => <Object?>[day, title, verse, hadith, prayer];
}
