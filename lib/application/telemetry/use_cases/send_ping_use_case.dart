import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/telemetry/interfaces/telemetry_interface.dart';

/// The anonymous usage ping with the board's place and look.
@injectable
final class SendPingUseCase {
  const SendPingUseCase(this._telemetry, this._settings);

  final TelemetryInterface _telemetry;
  final SettingsRepositoryInterface _settings;

  Future<void> call({required bool firstOpen, required String version}) {
    final BoardSettingsReadModel s = _settings.read();
    return _telemetry.ping(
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
