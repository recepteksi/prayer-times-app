import 'package:material_ui/material_ui.dart';

/// Centres the morning prayer pill on [x], but keeps it inside the box it is
/// laid over.
class FajrBadgeDelegate extends SingleChildLayoutDelegate {
  const FajrBadgeDelegate(this.x);

  final double x;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final double free = size.width - childSize.width;
    return Offset(
      (x - childSize.width / 2).clamp(0, free < 0 ? 0 : free),
      (size.height - childSize.height) / 2,
    );
  }

  @override
  bool shouldRelayout(FajrBadgeDelegate old) => old.x != x;
}
