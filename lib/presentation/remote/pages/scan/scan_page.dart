import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:prayer_times_tv/presentation/remote/pages/scan/body/scan_body.dart';

/// The app's own camera screen for a TV's pairing QR (`mobile_scanner`: the
/// phone's camera on Android and iPhone/iPad, the Mac's camera, the browser's
/// camera on the web). [open] shows it and completes with the first QR text it
/// reads, or null when it was closed without one. When the camera cannot
/// start (refused, missing) it says so and the paste box stays the way in.
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  static Future<String?> open(BuildContext context) => Navigator.of(
    context,
  ).push<String>(MaterialPageRoute<String>(builder: (_) => const ScanPage()));

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final MobileScannerController _camera = MobileScannerController(
    formats: const <BarcodeFormat>[BarcodeFormat.qrCode],
  );
  bool _done = false;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _read(BarcodeCapture capture) {
    if (_done) return;
    for (final Barcode code in capture.barcodes) {
      final String? text = code.rawValue;
      if (text != null && text.isNotEmpty) {
        _done = true;
        Navigator.of(context).pop(text);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) =>
      ScanBody(camera: _camera, onDetect: _read);
}
