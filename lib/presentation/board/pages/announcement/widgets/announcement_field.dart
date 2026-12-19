import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/announcement/rules/announcement_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_radii.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// The announcement's text box. Focused, it opens the TV's keyboard; on the
/// remote ▼ leaves it for the buttons ([onDown]), as the caret would never
/// leave a box of many lines. At most `AnnouncementRules.maxLength`
/// characters (counted under it).
class AnnouncementField extends StatelessWidget {
  const AnnouncementField({
    required this.controller,
    required this.focusNode,
    required this.onDown,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onDown;

  static const int _shownLines = 6;
  static const double _border = 2;
  static const double _idleAlpha = .3;

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.arrowDown) {
      onDown();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  OutlineInputBorder _line(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadii.menuButton),
    borderSide: BorderSide(color: color, width: _border),
  );

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: _key,
    child: TextField(
      controller: controller,
      focusNode: focusNode,
      minLines: _shownLines,
      maxLines: _shownLines,
      maxLength: AnnouncementRules.maxLength,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      cursorColor: AppPalette.accent,
      style: const TextStyle(
        color: AppPalette.ink,
        fontSize: AppSizes.textMode,
      ),
      decoration: InputDecoration(
        hintText: strings.announcementHint,
        hintStyle: const TextStyle(color: AppPalette.muted),
        counterStyle: const TextStyle(
          color: AppPalette.muted,
          fontSize: AppSizes.textSmall,
        ),
        filled: true,
        fillColor: AppPalette.card,
        contentPadding: const EdgeInsets.all(AppSpacing.xxl),
        enabledBorder: _line(AppPalette.muted.withValues(alpha: _idleAlpha)),
        focusedBorder: _line(AppPalette.accent),
      ),
    ),
  );
}
