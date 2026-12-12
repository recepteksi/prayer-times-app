import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/board/interfaces/network_time_interface.dart';

/// How far the device clock is behind the internet's time; null offline.
@injectable
final class ReadNetworkTimeUseCase {
  const ReadNetworkTimeUseCase(this._time);

  final NetworkTimeInterface _time;

  Future<Duration?> call() => _time.offset();
}
