import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';

/// The square the TV's code goes in, drawn over the camera in the accent
/// colour; the whole picture is read, the square only guides the hand.
class ScanFrame extends StatelessWidget {
  const ScanFrame({super.key});

  static const double _share = 0.7;
  static const double _line = 3;
  static const double _corner = 16;
  static const double _square = 1;

  @override
  Widget build(BuildContext context) => Center(
    child: FractionallySizedBox(
      widthFactor: _share,
      child: AspectRatio(
        aspectRatio: _square,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: AppPalette.accent, width: _line),
            borderRadius: BorderRadius.circular(_corner),
          ),
        ),
      ),
    ),
  );
}
