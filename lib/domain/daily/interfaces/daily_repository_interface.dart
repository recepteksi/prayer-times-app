import 'package:prayer_times_tv/domain/daily/read_models/daily_entry_read_model.dart';

/// The daily verse, hadith and prayer, bundled in the APK so the board never
/// needs Wi-Fi for them. [forDate] is null only when the content is missing;
/// [length] is the number of days it holds.
abstract interface class DailyRepositoryInterface {
  Future<void> load();

  int get length;

  DailyEntryReadModel? forDate(DateTime date);
}
