import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';

/// A box for a TV's pairing link (pasted, when the camera cannot open it in
/// the app) and the button that adds the TV; the box empties once it is used.
/// Its hint wraps on a narrow phone instead of being cut.
class LinkField extends StatefulWidget {
  const LinkField({required this.busy, required this.onAdd, super.key});

  final bool busy;
  final Future<void> Function(String link) onAdd;

  @override
  State<LinkField> createState() => _LinkFieldState();
}

class _LinkFieldState extends State<LinkField> {
  static const int _hintLines = 3;

  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (widget.busy || _text.text.trim().isEmpty) return;
    await widget.onAdd(_text.text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Expanded(
        child: TextField(
          controller: _text,
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: AppSizes.textBody,
          ),
          decoration: InputDecoration(
            hintText: strings.tvsPaste,
            hintMaxLines: _hintLines,
            hintStyle: const TextStyle(color: AppPalette.muted),
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) => _add(),
        ),
      ),
      const SizedBox(width: AppSpacing.l),
      AppButton(
        label: strings.tvsAdd,
        size: AppButtonSizeEnum.touch,
        onPressed: _add,
      ),
    ],
  );
}
