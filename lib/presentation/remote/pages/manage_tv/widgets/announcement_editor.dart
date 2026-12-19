import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/announcement/rules/announcement_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';

/// The TV's announcement, written on the phone: the text box (as long as the
/// TV allows), Save and show, and Remove when there is one.
class AnnouncementEditor extends StatefulWidget {
  const AnnouncementEditor({
    required this.text,
    required this.onSave,
    super.key,
  });

  final String text;
  final ValueChanged<String> onSave;

  @override
  State<AnnouncementEditor> createState() => _AnnouncementEditorState();
}

class _AnnouncementEditorState extends State<AnnouncementEditor> {
  late final TextEditingController _text = TextEditingController(
    text: widget.text,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const SizedBox(height: AppSpacing.s),
      TextField(
        controller: _text,
        maxLength: AnnouncementRules.maxLength,
        minLines: AppSizes.editorLines,
        maxLines: AnnouncementRules.maxLines,
        style: const TextStyle(
          color: AppPalette.ink,
          fontSize: AppSizes.textBody,
        ),
        decoration: InputDecoration(
          hintText: strings.announcementHint,
          hintStyle: const TextStyle(color: AppPalette.muted),
          border: const OutlineInputBorder(),
        ),
      ),
      Wrap(
        spacing: AppSpacing.l,
        runSpacing: AppSpacing.s,
        children: <Widget>[
          AppButton(
            label: strings.announcementSave,
            size: AppButtonSizeEnum.touch,
            onPressed: () => widget.onSave(_text.text),
          ),
          if (widget.text.isNotEmpty)
            AppButton(
              label: strings.announcementRemove,
              size: AppButtonSizeEnum.touch,
              onPressed: () {
                _text.clear();
                widget.onSave(_text.text);
              },
            ),
        ],
      ),
    ],
  );
}
