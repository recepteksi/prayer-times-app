import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/daily/interfaces/daily_repository_interface.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_entry_read_model.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_passage_read_model.dart';
import 'package:prayer_times_tv/domain/daily/rules/daily_rules.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:quran_sync/quran_sync.dart';

/// The day's verse, hadith and prayer. On the English board the verse comes
/// from the Quran's English meal (with the same Arabic), and the hadith and
/// prayer, which exist in Turkish only, are left out — also when the Quran
/// text is not available.
@injectable
final class GetDailyEntryUseCase {
  const GetDailyEntryUseCase(this._daily, this._quran);

  final DailyRepositoryInterface _daily;
  final QuranSessionInterface _quran;

  Future<DailyEntryReadModel?> call({
    required DateTime now,
    required BoardLanguageEnum language,
  }) async {
    final DailyEntryReadModel? entry = _daily.forDate(now);
    if (entry == null || language == BoardLanguageEnum.tr) return entry;
    final (int, int, int)? range = DailyRules.verseRange(
      entry.verse?.reference ?? CharConstants.empty,
    );
    if (!_quran.available || range == null) return entry.english(null);
    final (int surah, int from, int to) = range;
    final List<Ayah> ayahs = await Future.wait(<Future<Ayah>>[
      for (int a = from; a <= to && a <= _quran.text.ayahCount(surah); a++)
        _quran.text.ayah(surah, a),
    ]);
    return entry.english(
      DailyPassageReadModel(
        arabic: entry.verse?.arabic,
        text: ayahs.map((Ayah a) => a.mealIn(QuranLang.en)).join(' '),
        reference:
            '${_quran.text.surah(surah).name(QuranLang.en)} $surah:${from == to ? from : '$from-$to'}',
      ),
    );
  }
}
