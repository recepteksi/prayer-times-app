import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/layout/app_scaffold.dart';
import 'package:prayer_times_tv/presentation/remote/pages/scan/widgets/scan_error.dart';
import 'package:prayer_times_tv/presentation/remote/pages/scan/widgets/scan_frame.dart';

/// The camera screen's layout: the camera picture under the title, the
/// square the code goes in, and [ScanError] when the camera cannot start.
/// Every picture goes to [onDetect].
class ScanBody extends StatelessWidget {
  const ScanBody({required this.camera, required this.onDetect, super.key});

  final MobileScannerController camera;
  final void Function(BarcodeCapture capture) onDetect;

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: strings.tvsScan,
    body: MobileScanner(
      controller: camera,
      onDetect: onDetect,
      errorBuilder: (_, _) => const ScanError(),
      overlayBuilder: (_, _) => const ScanFrame(),
    ),
  );
}
