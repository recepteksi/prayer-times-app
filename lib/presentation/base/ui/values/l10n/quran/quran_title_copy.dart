import 'package:prayer_times_tv/domain/quran/read_models/quran_title_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// What is being read, in words: a passage by its name, the whole Quran by
/// the surah it is at.
String quranTitleCopy(QuranTitleReadModel title) =>
    title.whole ? strings.quranWhole(title.name) : title.name;
