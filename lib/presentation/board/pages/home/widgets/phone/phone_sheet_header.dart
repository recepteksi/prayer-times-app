import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_icon_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// Phones and tablets: the top line of a bottom sheet — ← one level up (only
/// with [onBack]: a sub-menu or picker), the [title], and ✕ ([onClose]),
/// which closes the whole sheet. They stand for the TV panel's "Geri" and
/// "Kapat" rows.
class PhoneSheetHeader extends StatelessWidget {
  const PhoneSheetHeader({
    required this.title,
    required this.onClose,
    super.key,
    this.onBack,
  });

  static const double _icon = 24;
  static const double _title = 20;
  static const double _titleIndent = 12;

  final String title;
  final VoidCallback onClose;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      if (onBack case final VoidCallback back)
        AppIconButton(
          icon: Icons.arrow_back,
          tooltip: strings.back,
          onPressed: back,
          size: _icon,
        )
      else
        const SizedBox(width: _titleIndent),
      Expanded(
        child: AppText(
          title,
          maxLines: ValueConstants.two,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: _title,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      AppIconButton(
        icon: Icons.close,
        tooltip: strings.close,
        onPressed: onClose,
        size: _icon,
      ),
    ],
  );
}
