import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/remote/pages/tvs/widgets/tv_name_field.dart';
import 'package:prayer_times_tv/presentation/remote/pages/tvs/widgets/tv_presence_line.dart';

/// One TV on the phone: its name on this phone, else its place (or "TV"),
/// the place under a name, its status (waiting with the
/// code the TV shows, linked, removed by the TV), whether a linked one is
/// online ([busy]: being asked), a button that opens a linked
/// TV, one that opens a box to name it (owner 2026-12-20: to tell TVs
/// apart), and one that removes it from the phone, asked twice so a slip does
/// not.
class TvTile extends StatefulWidget {
  const TvTile({
    required this.tv,
    required this.busy,
    required this.onOpen,
    required this.onForget,
    required this.onRename,
    super.key,
  });

  final LinkedTvReadModel tv;
  final bool busy;
  final VoidCallback onOpen;
  final VoidCallback onForget;
  final ValueChanged<String> onRename;

  @override
  State<TvTile> createState() => _TvTileState();
}

class _TvTileState extends State<TvTile> {
  bool _armed = false;
  bool _naming = false;

  @override
  Widget build(BuildContext context) {
    final LinkedTvReadModel tv = widget.tv;
    final String status = switch (tv.status) {
      LinkedTvStatusEnum.waiting => strings.tvWaiting(tv.code),
      LinkedTvStatusEnum.linked => strings.tvLinked,
      LinkedTvStatusEnum.removed => strings.tvRemoved,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.panel,
          border: Border.all(color: AppPalette.hairline),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppText(
                tv.title.isEmpty ? strings.tvUnnamed : tv.title,
                style: const TextStyle(
                  color: AppPalette.ink,
                  fontSize: AppSizes.textNotice,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (tv.name.isNotEmpty && tv.label.isNotEmpty)
                AppText(
                  tv.label,
                  style: const TextStyle(
                    color: AppPalette.muted,
                    fontSize: AppSizes.textBody,
                  ),
                ),
              const SizedBox(height: AppSpacing.xs),
              AppText(
                status,
                style: const TextStyle(
                  color: AppPalette.muted,
                  fontSize: AppSizes.textBody,
                ),
              ),
              if (tv.status == LinkedTvStatusEnum.linked)
                TvPresenceLine(tv: tv, busy: widget.busy),
              if (_naming) ...<Widget>[
                const SizedBox(height: AppSpacing.l),
                TvNameField(
                  name: tv.name,
                  onSave: (String name) {
                    setState(() => _naming = false);
                    widget.onRename(name);
                  },
                ),
              ],
              const SizedBox(height: AppSpacing.l),
              Wrap(
                spacing: AppSpacing.l,
                runSpacing: AppSpacing.s,
                children: <Widget>[
                  if (tv.status == LinkedTvStatusEnum.linked)
                    AppButton(
                      label: strings.settings,
                      size: AppButtonSizeEnum.touch,
                      onPressed: widget.onOpen,
                    ),
                  if (!_naming)
                    AppButton(
                      label: strings.tvName,
                      size: AppButtonSizeEnum.touch,
                      onPressed: () => setState(() => _naming = true),
                    ),
                  AppButton(
                    label: _armed ? strings.tvForgetSure : strings.tvForget,
                    size: AppButtonSizeEnum.touch,
                    onPressed: () {
                      if (_armed) return widget.onForget();
                      setState(() => _armed = true);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
