import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_entry_read_model.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_passage_read_model.dart';
import 'package:prayer_times_tv/infrastructure/daily/repositories/daily_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('daily content: one complete entry for every day of the year', () async {
    final DailyRepository repo = DailyRepository();
    await repo.load();
    expect(repo.length, 365);
    int withArabic = 0;
    for (
      DateTime d = DateTime.utc(2028);
      d.year == 2028;
      d = d.add(const Duration(days: 1))
    ) {
      final DailyEntryReadModel e = repo.forDate(d)!;
      for (final DailyPassageReadModel? p in <DailyPassageReadModel?>[
        e.verse,
        e.hadith,
        e.prayer,
      ]) {
        expect(p, isNotNull, reason: 'day ${e.day}');
        expect(p!.text.length, greaterThan(15), reason: 'day ${e.day}');
        expect(
          '('.allMatches(p.text).length,
          ')'.allMatches(p.text).length,
          reason: 'day ${e.day}: ${p.text}',
        );
      }
      expect(
        e.verse!.reference,
        matches(RegExp(r'\d+/\d+')),
        reason: 'day ${e.day}',
      );
      if (e.verse!.arabic != null) withArabic++;
    }
    expect(withArabic, greaterThan(300));
    expect(
      repo.forDate(DateTime.utc(2026, 3))!.day,
      repo.forDate(DateTime.utc(2027, 3))!.day,
    );
    expect(repo.forDate(DateTime.utc(2026))!.day, 1);
  });
}
