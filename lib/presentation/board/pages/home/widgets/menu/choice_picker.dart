import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_preview_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_sheet_header.dart';

/// A grid of choices in sections, inside the menu panel, for the remote:
/// arrows move (by hand, like `PlacePicker`), OK picks, Back closes. Up and
/// down keep the column inside a section and jump between sections.
/// [sections] are (heading, labels); indexes run on across sections. A
/// section without labels shows [emptyNote] under its heading. [note] is a
/// line under the title that stays while the grid scrolls.
/// [pictureOf] makes a cell a picture choice (`AppPreviewButton`): it gives
/// the cell's preview bytes (null while loading) and caption, or null for a
/// plain cell.
///
/// With [touch] (phones and tablets) it is the body of the bottom sheet: a
/// header with ← ([onClose], one level up) and ✕ ([onExit], the whole sheet),
/// finger-sized cells, and a grid as tall as the sheet allows.
class ChoicePicker extends StatefulWidget {
  const ChoicePicker({
    required this.title,
    required this.sections,
    this.emptyNote,
    this.note,
    required this.initial,
    required this.onPicked,
    required this.onClose,
    super.key,
    this.columns = defaultColumns,
    this.touch = false,
    this.onExit,
    this.pictureOf,
  });

  static const int defaultColumns = 4;

  final String title;
  final List<(String, List<String>)> sections;
  final String? emptyNote;
  final Widget? note;
  final int initial;
  final ValueChanged<int> onPicked;
  final VoidCallback onClose;
  final int columns;
  final bool touch;
  final VoidCallback? onExit;
  final ({Uint8List? preview, String caption})? Function(int index)? pictureOf;

  @override
  State<ChoicePicker> createState() => _ChoicePickerState();
}

class _ChoicePickerState extends State<ChoicePicker> {
  static const double _centre = .5;
  static const double _gap = 8;
  static const double _headingTop = 10;
  static const double _headingSpacing = .4;

  late final List<FocusNode> _nodes;
  late final List<int> _sectionStart;

  @override
  void initState() {
    super.initState();
    final total = widget.sections.fold(
      ValueConstants.zero,
      (n, s) => n + s.$2.length,
    );
    _nodes = List.generate(total, (_) => FocusNode());
    var at = ValueConstants.zero;
    _sectionStart = [
      for (final s in widget.sections) (at += s.$2.length) - s.$2.length,
    ];
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focus(
        widget.initial.clamp(ValueConstants.zero, total - ValueConstants.one),
      ),
    );
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _focus(int i) {
    if (!mounted || i < ValueConstants.zero || i >= _nodes.length) return;
    _nodes[i].requestFocus();
    final ctx = _nodes[i].context;
    if (ctx != null) Scrollable.ensureVisible(ctx, alignment: _centre);
  }

  int _vertical(int i, int dir) {
    final sec = _sectionStart.lastIndexWhere((s) => s <= i);
    final start = _sectionStart[sec];
    final len = widget.sections[sec].$2.length;
    final col = (i - start) % widget.columns;
    final j = i + dir * widget.columns;
    if (j >= start && j < start + len) return j;
    if (dir > ValueConstants.zero &&
        sec + ValueConstants.one < widget.sections.length) {
      return (_sectionStart[sec + ValueConstants.one] + col).clamp(
        ValueConstants.zero,
        _nodes.length - ValueConstants.one,
      );
    }
    if (dir < ValueConstants.zero && sec > ValueConstants.zero) {
      final pStart = _sectionStart[sec - ValueConstants.one];
      final pLen = widget.sections[sec - ValueConstants.one].$2.length;
      if (pLen == ValueConstants.zero) return i;
      final lastRow =
          (pLen - ValueConstants.one) ~/ widget.columns * widget.columns;
      return pStart +
          (lastRow + col).clamp(ValueConstants.zero, pLen - ValueConstants.one);
    }
    return i;
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.goBack || k == LogicalKeyboardKey.escape) {
      widget.onClose();
      return KeyEventResult.handled;
    }
    final i = _nodes.indexWhere((n) => n.hasFocus);
    final next = switch (k) {
      LogicalKeyboardKey.arrowRight => i + ValueConstants.one,
      LogicalKeyboardKey.arrowLeft => i - ValueConstants.one,
      LogicalKeyboardKey.arrowDown => _vertical(i, ValueConstants.one),
      LogicalKeyboardKey.arrowUp => _vertical(i, ValueConstants.minusOne),
      _ => null,
    };
    if (next == null) return KeyEventResult.ignored;
    _focus(
      i < ValueConstants.zero
          ? ValueConstants.zero
          : next.clamp(ValueConstants.zero, _nodes.length - ValueConstants.one),
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final Widget grid = SingleChildScrollView(
      child: LayoutBuilder(
        builder: (context, box) {
          final cell =
              (box.maxWidth - _gap * (widget.columns - ValueConstants.one)) /
              widget.columns;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (s, (heading, labels)) in widget.sections.indexed) ...[
                Padding(
                  padding: const EdgeInsets.only(
                    top: _headingTop,
                    bottom: AppSpacing.s,
                  ),
                  child: AppText(
                    heading,
                    style: TextStyle(
                      color: AppPalette.accent,
                      fontSize: AppSizes.textBody,
                      letterSpacing: _headingSpacing,
                    ),
                  ),
                ),
                if (labels.isEmpty && widget.emptyNote != null)
                  AppText(
                    widget.emptyNote!,
                    style: const TextStyle(
                      color: AppPalette.muted,
                      fontSize: AppSizes.textBody,
                    ),
                  ),
                Wrap(
                  spacing: _gap,
                  runSpacing: _gap,
                  children: [
                    for (final (j, label) in labels.indexed)
                      SizedBox(
                        width: cell,
                        child: switch (widget.pictureOf?.call(
                          _sectionStart[s] + j,
                        )) {
                          final picture? => AppPreviewButton(
                            label: label,
                            caption: picture.caption,
                            preview: picture.preview,
                            focusNode: _nodes[_sectionStart[s] + j],
                            onPressed: () =>
                                widget.onPicked(_sectionStart[s] + j),
                          ),
                          null => AppButton(
                            label: label,
                            focusNode: _nodes[_sectionStart[s] + j],
                            onPressed: () =>
                                widget.onPicked(_sectionStart[s] + j),
                            size: widget.touch
                                ? AppButtonSizeEnum.touch
                                : AppButtonSizeEnum.choice,
                          ),
                        },
                      ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
    if (widget.touch) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PhoneSheetHeader(
            title: widget.title,
            onBack: widget.onClose,
            onClose: widget.onExit ?? widget.onClose,
          ),
          ?widget.note,
          Flexible(child: grid),
        ],
      );
    }
    return Focus(
      onKeyEvent: _onKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppText(
            widget.title,
            style: const TextStyle(
              color: AppPalette.ink,
              fontSize: AppSizes.textPickerTitle,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText(
            strings.pickerHint,
            style: const TextStyle(
              color: AppPalette.muted,
              fontSize: AppSizes.textSmall,
            ),
          ),
          ?widget.note,
          const SizedBox(height: AppSpacing.l),
          SizedBox(height: AppSizes.pickerHeight, child: grid),
        ],
      ),
    );
  }
}
