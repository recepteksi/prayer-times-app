import 'package:material_ui/material_ui.dart';

/// The board's fixed canvas ([base], 1280×720 or 720×1280) scaled to fit the
/// space. With [stretch] (a phone) the canvas takes the screen's shape, so the
/// board fills it instead of leaving empty bands: sideways up to [_maxWide]
/// times wider, upright from [_minTall] to [_maxTall] times as tall; the layouts
/// are anchored to both edges for this.
class FittedCanvas extends StatelessWidget {
  const FittedCanvas({
    required this.base,
    required this.stretch,
    required this.child,
    super.key,
  });

  static const double _maxWide = 1.35;
  static const double _minTall = .88;
  static const double _maxTall = 1.25;

  final Size base;
  final bool stretch;
  final Widget child;

  Size _canvas(BoxConstraints c) {
    if (!stretch || !c.hasBoundedWidth || !c.hasBoundedHeight) {
      return base;
    }
    final double w = c.maxWidth, h = c.maxHeight;
    if (w <= 0 || h <= 0) return base;
    return base.width > base.height
        ? Size(
            (base.height * w / h).clamp(base.width, base.width * _maxWide),
            base.height,
          )
        : Size(
            base.width,
            (base.width * h / w).clamp(
              base.height * _minTall,
              base.height * _maxTall,
            ),
          );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) => FittedBox(
      child: SizedBox.fromSize(size: _canvas(c), child: child),
    ),
  );
}
