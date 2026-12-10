import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_icon_button.dart';

/// Phones and tablets: the icons above the board, where mobile apps keep
/// them — the Quran menu (on the Kur'an tab, [onQuranMenu] not null) and the
/// settings. They stand for the remote's OK. On a sideways phone (no tabs)
/// [onSwitchMode] adds a button to the other mode first, showing that mode's
/// icon ([quranMode] = the Quran is on screen now).
class PhoneTopBar extends StatelessWidget {
  const PhoneTopBar({
    required this.onSettings,
    required this.onQuranMenu,
    this.onSwitchMode,
    this.quranMode = false,
    super.key,
  });

  static const double _icon = 26;

  final VoidCallback onSettings;
  final VoidCallback? onQuranMenu;
  final VoidCallback? onSwitchMode;
  final bool quranMode;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        if (onSwitchMode case final VoidCallback switchMode)
          AppIconButton(
            onPressed: switchMode,
            tooltip: quranMode ? strings.barModeTimes : strings.barModeQuran,
            icon: quranMode ? Icons.schedule : Icons.menu_book,
            size: _icon,
            color: AppPalette.accent,
          ),
        if (onQuranMenu case final VoidCallback open)
          AppIconButton(
            onPressed: open,
            tooltip: strings.quranMenuTitle,
            icon: Icons.menu_book_outlined,
            size: _icon,
            color: AppPalette.ink,
          ),
        AppIconButton(
          onPressed: onSettings,
          tooltip: strings.settings,
          icon: Icons.settings_outlined,
          size: _icon,
          color: AppPalette.ink,
        ),
      ],
    ),
  );
}
