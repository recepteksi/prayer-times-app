import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/background/interfaces/background_repository_interface.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_download_read_model.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';

/// Brings every photo of the list to the device at full size, one after the
/// other, so any of them can be chosen without the internet later. Photos
/// already there are not fetched again. Two failures in a row end it (no
/// internet); the next call goes on with what is missing. Cancelling the
/// stream stops it after the photo being fetched.
@injectable
final class DownloadBackgroundsUseCase {
  const DownloadBackgroundsUseCase(this._backgrounds);

  static const int _giveUpAfter = 2;

  final BackgroundRepositoryInterface _backgrounds;

  Stream<BackgroundDownloadReadModel> call(
    List<BackgroundOptionReadModel> options,
  ) async* {
    final Set<String> here = _backgrounds.savedIds();
    final List<BackgroundOptionReadModel> missing = <BackgroundOptionReadModel>[
      for (final BackgroundOptionReadModel o in options)
        if (!here.contains(o.id)) o,
    ];
    int done = options.length - missing.length;
    int failures = ValueConstants.zero;
    BackgroundDownloadReadModel at({required bool running}) =>
        BackgroundDownloadReadModel(
          done: done,
          total: options.length,
          running: running,
        );
    for (final BackgroundOptionReadModel o in missing) {
      yield at(running: true);
      if (await _backgrounds.save(o)) {
        done++;
        failures = ValueConstants.zero;
      } else if (++failures == _giveUpAfter) {
        break;
      }
    }
    yield at(running: false);
  }
}
