import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/telemetry/interfaces/telemetry_interface.dart';
import 'package:prayer_times_tv/domain/telemetry/rules/telemetry_rules.dart';

/// The anonymous usage ping with the board's place and look, on its own
/// schedule (`TelemetryRules`): asked every minute, it pings only when due;
/// the first ping of a start is the "app_open".
@lazySingleton
final class SendPingUseCase {
  SendPingUseCase(this._telemetry, this._settings);

  final TelemetryInterface _telemetry;
  final SettingsRepositoryInterface _settings;
  DateTime _nextAt = DateTime.now().add(TelemetryRules.firstPingAfter);
  bool _sent = false;

  Future<void> call({required String version}) async {
    final DateTime now = DateTime.now();
    if (now.isBefore(_nextAt)) return;
    _nextAt = now.add(TelemetryRules.pingEvery);
    final bool firstOpen = !_sent;
    _sent = true;
    final BoardSettingsReadModel s = _settings.read();
    await _telemetry.ping(
      firstOpen: firstOpen,
      installId: s.installId,
      version: version,
      place: '${s.place.diyanetId} ${s.place.label}',
      design: s.design.name,
      colors: s.colors.name,
      font: s.font.name,
    );
  }
}
