import 'package:prayer_times_tv/core/base/base_read_model.dart';

/// How far the download of all background photos is: [done] of [total] are
/// on the device, [running] while it goes on. It stopped early ([partly])
/// when photos are still missing and nothing runs.
final class BackgroundDownloadReadModel extends BaseReadModel {
  const BackgroundDownloadReadModel({
    required this.done,
    required this.total,
    required this.running,
  });

  final int done;
  final int total;
  final bool running;

  bool get partly => !running && done < total;

  @override
  List<Object?> get props => <Object?>[done, total, running];
}
