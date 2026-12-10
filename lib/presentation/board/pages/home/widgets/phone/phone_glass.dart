import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';

/// A small translucent pill for buttons that float over the board on a
/// sideways phone, so they stay readable on any design.
class PhoneGlass extends StatelessWidget {
  const PhoneGlass({required this.child, super.key});

  static const double _radius = 28;

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppPalette.glass,
      borderRadius: BorderRadius.circular(_radius),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
      child: child,
    ),
  );
}
