import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/remote/use_cases/publish_remote_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/take_remote_use_case.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_inbox_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_map_rules.dart';

/// The board's turn with its phones, once a minute: take what they sent, let
/// the board `apply` a change (it fetches what a change needs), then report
/// the settings the board now `shows`, with its place's name (each step keeps its own
/// schedule, so most turns ask the site nothing).
@injectable
final class ExchangeRemoteUseCase {
  const ExchangeRemoteUseCase(this._take, this._publish);

  final TakeRemoteUseCase _take;
  final PublishRemoteUseCase _publish;

  Future<void> call({
    required Future<void> Function(Map<String, Object?> patch) apply,
    required BoardSettingsReadModel Function() shows,
    DateTime? now,
  }) async {
    final DateTime at = now ?? DateTime.now();
    final RemoteInboxReadModel inbox = await _take(now: at);
    if (inbox.hasPatch) await apply(inbox.patch);
    final BoardSettingsReadModel settings = shows();
    await _publish(
      settings: SettingsMapRules.toMap(settings),
      label: settings.place.label,
      now: at,
    );
  }
}
