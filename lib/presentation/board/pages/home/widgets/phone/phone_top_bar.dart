import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_icon_button.dart';

/// Phones and tablets: the icons above the board, where mobile apps keep
/// them — the Quran menu (on the Kur'an tab, [onQuranMenu] not null) and the
/// settings. They stand for the remote's OK.
class PhoneTopBar extends StatelessWidget {
  const PhoneTopBar({
    required this.onSettings,
    required this.onQuranMenu,
    super.key,
  });

  static const double _icon = 26;

  final VoidCallback onSettings;
  final VoidCallback? onQuranMenu;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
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
