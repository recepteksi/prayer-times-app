import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';

/// A box for a TV's name on this phone, filled with its current name, and
/// the button that saves it (an empty box takes the name away).
class TvNameField extends StatefulWidget {
  const TvNameField({required this.name, required this.onSave, super.key});

  final String name;
  final ValueChanged<String> onSave;

  @override
  State<TvNameField> createState() => _TvNameFieldState();
}

class _TvNameFieldState extends State<TvNameField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.name,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() => widget.onSave(_text.text);

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Expanded(
        child: TextField(
          controller: _text,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: <TextInputFormatter>[
            LengthLimitingTextInputFormatter(RemoteRules.maxName),
          ],
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: AppSizes.textBody,
          ),
          decoration: InputDecoration(
            hintText: strings.tvNameHint,
            hintStyle: const TextStyle(color: AppPalette.muted),
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) => _save(),
        ),
      ),
      const SizedBox(width: AppSpacing.l),
      AppButton(
        label: strings.tvNameSave,
        size: AppButtonSizeEnum.touch,
        onPressed: _save,
      ),
    ],
  );
}
