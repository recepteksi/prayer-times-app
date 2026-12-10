import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_opacity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_tab.dart';

/// Phones and tablets: the two modes as bottom tabs, "Vakitler" and
/// "Kur'an" (the remote's ▲ ▼ / channel ±). [onSwitch] runs when the other
/// tab is tapped.
class PhoneTabBar extends StatelessWidget {
  const PhoneTabBar({
    required this.quranMode,
    required this.onSwitch,
    super.key,
  });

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
        Expanded(
          child: PhoneTab(
            icon: Icons.schedule,
            label: strings.barModeTimes,
            selected: !quranMode,
            onTap: onSwitch,
          ),
        ),
        Expanded(
          child: PhoneTab(
            icon: Icons.menu_book,
            label: strings.barModeQuran,
            selected: quranMode,
            onTap: onSwitch,
          ),
        ),
      ],
    ),
  );
}
