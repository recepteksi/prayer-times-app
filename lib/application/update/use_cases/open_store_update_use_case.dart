import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/update/interfaces/update_interface.dart';

/// Opens the store's own update for a Google Play or App Store copy (false
/// when the store could not be opened).
@injectable
final class OpenStoreUpdateUseCase {
  const OpenStoreUpdateUseCase(this._update);

  final UpdateInterface _update;

  Future<bool> call() => _update.openStore();
}
