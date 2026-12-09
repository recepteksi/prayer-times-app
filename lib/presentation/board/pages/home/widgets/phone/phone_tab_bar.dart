import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_opacity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// Phones and tablets: the two modes as bottom tabs, "Vakitler" and
/// "Kur'an" (the remote's ▲ ▼ / channel ±). [onSwitch] runs when the other
/// tab is tapped.
class PhoneTabBar extends StatelessWidget {
  const PhoneTabBar({
    required this.quranMode,
    required this.onSwitch,
    super.key,
  });

  static const double _icon = 24;
  static const double _label = 12;

  final bool quranMode;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(
        top: BorderSide(
          color: AppPalette.white.withValues(alpha: AppOpacity.pillFill),
        ),
      ),
    ),
    child: Row(
      children: <Widget>[
        _tab(Icons.schedule, strings.barModeTimes, selected: !quranMode),
        _tab(Icons.menu_book, strings.barModeQuran, selected: quranMode),
      ],
    ),
  );

  Widget _tab(IconData icon, String label, {required bool selected}) {
    final Color color = selected ? AppPalette.accent : AppPalette.muted;
    return Expanded(
      child: InkResponse(
        onTap: selected ? null : onSwitch,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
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
      ),
    );
  }
}
