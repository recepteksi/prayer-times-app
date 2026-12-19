import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// One setting on the manage screen: what it is now, and a tap to change it.
class ManageRow extends StatelessWidget {
  const ManageRow({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: AppText(
      label,
      style: const TextStyle(
        color: AppPalette.ink,
        fontSize: AppSizes.textButton,
      ),
    ),
    trailing: const Icon(Icons.chevron_right, color: AppPalette.muted),
    onTap: onTap,
  );
}
