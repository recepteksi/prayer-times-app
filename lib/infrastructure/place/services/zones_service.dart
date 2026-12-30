import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_service.dart';
import 'package:prayer_times_tv/domain/board/rules/board_clock_rules.dart';
import 'package:prayer_times_tv/domain/place/interfaces/zones_interface.dart';
import 'package:timezone/timezone.dart';

/// The IANA zones from the `timezone` package's ten-year file (67 KB), read
/// only when a place abroad needs it: a board in Türkiye never does.
@LazySingleton(as: ZonesInterface)
class ZonesService extends BaseService implements ZonesInterface {
  static const String _data = 'packages/timezone/data/latest_10y.tzf';

  bool _loaded = false;

  @override
  Future<void> load() async {
    if (_loaded) return;
    _loaded = await guardOr(() async {
      final ByteData data = await rootBundle.load(_data);
      initializeDatabase(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      return true;
    }, false);
  }

  @override
  Duration offset(String zone, DateTime instant) => zone.isEmpty
      ? BoardClockRules.turkeyOffset
      : guardSyncOr(
          () =>
              getLocation(zone).timeZone(instant.millisecondsSinceEpoch).offset,
          instant.toLocal().timeZoneOffset,
        );
}
