import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';

/// A group of photo tiles in the phone's photo sheet (a sliver), [columns]
/// side by side; each row is as tall as its tallest name needs, so no name
/// is cut and no row is padded out.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid({required this.columns, required this.tiles, super.key});

  final int columns;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.panel),
    sliver: SliverToBoxAdapter(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double width =
              (box.maxWidth - AppSpacing.l * (columns - ValueConstants.one)) /
              columns;
          return Wrap(
            spacing: AppSpacing.l,
            runSpacing: AppSpacing.l,
            children: <Widget>[
              for (final Widget t in tiles) SizedBox(width: width, child: t),
            ],
          );
        },
      ),
    ),
  );
}
