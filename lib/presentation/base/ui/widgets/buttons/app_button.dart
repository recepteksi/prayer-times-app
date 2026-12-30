import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_opacity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// A row or cell of a menu, made for the remote: it turns the accent colour
/// while focused (the cursor), and it is never disabled — a disabled button
/// cannot hold the focus, so a press that cannot act now is ignored by its
/// [onPressed] instead. [size] picks the menu, location, choice or touch
/// measures; all but the choice rows wrap long labels. [primary]: the one main
/// action of a screen, filled with the accent and centred (focused: a ring).
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.focusNode,
    this.size = AppButtonSizeEnum.menu,
    this.fontFamily,
    this.primary = false,
  });

  final String label;
  final VoidCallback onPressed;
  final FocusNode? focusNode;
  final AppButtonSizeEnum size;
  final String? fontFamily;
  final bool primary;

  bool get _wraps =>
      size == AppButtonSizeEnum.menu ||
      size == AppButtonSizeEnum.touch ||
      size == AppButtonSizeEnum.place;

  @override
  Widget build(BuildContext context) => TextButton(
    focusNode: focusNode,
    onPressed: onPressed,
    style: ButtonStyle(
      alignment: primary ? Alignment.center : Alignment.centerLeft,
      side: WidgetStateProperty.resolveWith(
        (Set<WidgetState> s) => primary && s.contains(WidgetState.focused)
            ? const BorderSide(color: AppPalette.ink, width: AppSizes.focusRing)
            : BorderSide.none,
      ),
      padding: WidgetStatePropertyAll<EdgeInsets>(
        EdgeInsets.symmetric(
          horizontal: size.paddingX,
          vertical: size.paddingY,
        ),
      ),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      minimumSize: WidgetStatePropertyAll<Size>(
        Size(ValueConstants.zeroDouble, size.minHeight),
      ),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(size.radius),
        ),
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> s) => primary || s.contains(WidgetState.focused)
            ? AppPalette.accent
            : AppPalette.white.withValues(alpha: AppOpacity.fill),
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> s) => primary || s.contains(WidgetState.focused)
            ? AppPalette.focusInk
            : AppPalette.ink,
      ),
      textStyle: WidgetStatePropertyAll<TextStyle>(
        TextStyle(
          fontFamily: fontFamily,
          fontSize: size.fontSize,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    child: AppText(
      label,
      maxLines: _wraps ? null : ValueConstants.one,
      overflow: _wraps ? null : TextOverflow.ellipsis,
    ),
  );
}
