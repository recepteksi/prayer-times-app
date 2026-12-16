import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/sky_palette.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/backdrop/sky_painter.dart';

/// The sky behind the board, faded over [_fade] when [fadeKey] changes (part
/// of the day, design, colours). [horizonY] and [mosqueScale] are on a canvas
/// [baseHeight] tall and scale to the height it is given: the board's canvas
/// on a TV, the whole screen (system bars included) on a phone, so no dark
/// band shows around the board there.
class SkyLayer extends StatelessWidget {
  const SkyLayer({
    required this.palette,
    required this.horizonY,
    required this.mosqueScale,
    required this.baseHeight,
    required this.fadeKey,
    super.key,
  });

  static const Duration _fade = Duration(seconds: 2);

  final SkyPalette palette;
  final double horizonY;
  final double mosqueScale;
  final double baseHeight;
  final Object fadeKey;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double k = c.maxHeight / baseHeight;
        return AnimatedSwitcher(
          duration: _fade,
          layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
            fit: StackFit.expand,
            children: <Widget>[...previous, ?current],
          ),
          child: CustomPaint(
            key: ValueKey<Object>((fadeKey, k)),
            painter: SkyPainter(
              palette: palette,
              horizonY: horizonY * k,
              mosqueScale: mosqueScale * k,
            ),
          ),
        );
      },
    ),
  );
}
