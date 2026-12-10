import 'package:material_ui/material_ui.dart';

/// The board's fixed canvas ([base], 1280×720 or 720×1280) scaled to fit the
/// space. With [stretch] (a sideways phone, wider than 16:9) the canvas grows
/// wider, up to [_maxStretch] times, so the board fills the screen instead of
/// leaving empty sides; the layouts are anchored to both edges for this.
class FittedCanvas extends StatelessWidget {
  const FittedCanvas({
    required this.base,
    required this.stretch,
    required this.child,
    super.key,
  });

  static const double _maxStretch = 1.35;

  final Size base;
  final bool stretch;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) {
      final bool bounded = c.hasBoundedWidth && c.hasBoundedHeight;
      final double width = stretch && bounded && c.maxHeight > 0
          ? (base.height * c.maxWidth / c.maxHeight).clamp(
              base.width,
              base.width * _maxStretch,
            )
          : base.width;
      return FittedBox(
        child: SizedBox(width: width, height: base.height, child: child),
      );
    },
  );
}
