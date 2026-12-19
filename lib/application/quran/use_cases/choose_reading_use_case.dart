import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';

/// Chooses what is read — passage `passage` of the list, or the whole Quran
/// from `surah` : `ayah` — and reads it at once.
@injectable
final class ChooseReadingUseCase {
  const ChooseReadingUseCase(this._quran);

  final QuranSessionInterface _quran;

  Future<void> call({
    int? passage,
    int surah = ValueConstants.one,
    int ayah = ValueConstants.one,
  }) async {
    if (!_quran.available) return;
    if (passage != null) {
      _quran.choosePassage(passage);
    } else {
      _quran.chooseWhole(surah, ayah: ayah);
    }
    await _quran.start(paused: false);
  }
}
