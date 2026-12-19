import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// A heading inside a phone sheet's scroll view (a sliver): the sheet's
/// title when [top], else a muted group name.
class SheetHeading extends StatelessWidget {
  const SheetHeading(this.text, {super.key, this.top = false});

  final String text;
  final bool top;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.panel,
      top ? AppSpacing.panel : AppSpacing.section,
      AppSpacing.panel,
      AppSpacing.m,
    ),
    sliver: SliverToBoxAdapter(
      child: AppText(
        text,
        style: TextStyle(
          color: top ? AppPalette.ink : AppPalette.muted,
          fontSize: top ? AppSizes.textNotice : AppSizes.textBody,
        ),
      ),
    ),
  );
}
