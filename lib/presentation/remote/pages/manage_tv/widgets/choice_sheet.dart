import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// A list of choices from the bottom of the phone, the current one ticked;
/// [pick] gives the chosen value, or null when the sheet is closed.
class ChoiceSheet<T> extends StatelessWidget {
  const ChoiceSheet({
    required this.title,
    required this.choices,
    required this.current,
    super.key,
  });

  final String title;
  final List<(String, T)> choices;
  final T? current;

  static Future<T?> pick<T>(
    BuildContext context, {
    required String title,
    required List<(String, T)> choices,
    T? current,
  }) => showModalBottomSheet<T>(
    context: context,
    backgroundColor: AppPalette.panel,
    isScrollControlled: true,
    builder: (_) =>
        ChoiceSheet<T>(title: title, choices: choices, current: current),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * AppSizes.sheetHeight,
      ),
      child: ListView(
        shrinkWrap: true,
        children: <Widget>[
          ListTile(
            title: AppText(
              title,
              style: const TextStyle(
                color: AppPalette.muted,
                fontSize: AppSizes.textBody,
              ),
            ),
          ),
          for (final (String label, T value) in choices)
            ListTile(
              title: AppText(
                label,
                style: const TextStyle(
                  color: AppPalette.ink,
                  fontSize: AppSizes.textButton,
                ),
              ),
              trailing: value == current
                  ? Icon(Icons.check, color: AppPalette.accent)
                  : null,
              onTap: () => Navigator.of(context).pop(value),
            ),
        ],
      ),
    ),
  );
}
