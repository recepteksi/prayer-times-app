import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';

/// Chooses the reciter by id and reads at once with them.
@injectable
final class ChooseReciterUseCase {
  const ChooseReciterUseCase(this._quran);

  final QuranSessionInterface _quran;

  Future<void> call(String reciterId) async {
    if (!_quran.available) return;
    _quran.chooseReciter(reciterId);
    await _quran.start(paused: false);
  }
}
