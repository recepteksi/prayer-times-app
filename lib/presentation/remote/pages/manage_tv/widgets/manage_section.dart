import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// A titled group of rows on the manage screen, set apart by a hairline.
class ManageSection extends StatelessWidget {
  const ManageSection({required this.title, required this.rows, super.key});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.section),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppPalette.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.l),
            child: AppText(
              title,
              style: TextStyle(
                color: AppPalette.accent,
                fontSize: AppSizes.textNotice,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ...rows,
        ],
      ),
    ),
  );
}
