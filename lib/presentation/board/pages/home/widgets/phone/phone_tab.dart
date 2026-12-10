import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// One tab of the phone tab bar: icon over label, the [selected] one in the
/// accent; tapping the other one runs [onTap].
class PhoneTab extends StatelessWidget {
  const PhoneTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  static const double _icon = 24;
  static const double _label = 12;

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? AppPalette.accent : AppPalette.muted;
    return InkResponse(
      onTap: selected ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: _icon, color: color),
            AppText(
              label,
              style: TextStyle(
                fontSize: _label,
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
