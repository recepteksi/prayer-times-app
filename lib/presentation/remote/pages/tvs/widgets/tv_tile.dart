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

/// One TV on the phone: its place (or "TV"), its status (waiting with the
/// code the TV shows, linked, removed by the TV), a button that opens a linked
/// TV, and one that removes it from the phone, asked twice so a slip does not.
class TvTile extends StatefulWidget {
  const TvTile({
    required this.tv,
    required this.onOpen,
    required this.onForget,
    super.key,
  });

  final LinkedTvReadModel tv;
  final VoidCallback onOpen;
  final VoidCallback onForget;

  @override
  State<TvTile> createState() => _TvTileState();
}

class _TvTileState extends State<TvTile> {
  bool _armed = false;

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
                tv.label.isEmpty ? strings.tvUnnamed : tv.label,
                style: const TextStyle(
                  color: AppPalette.ink,
                  fontSize: AppSizes.textNotice,
                  fontWeight: FontWeight.w500,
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
