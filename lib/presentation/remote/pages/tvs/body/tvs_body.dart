import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/remote/cubit/tvs/tvs_cubit.dart';
import 'package:prayer_times_tv/domain/remote/enums/link_result_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_button_size_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/layout/app_scaffold.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/manage_tv_page.dart';
import 'package:prayer_times_tv/presentation/remote/pages/scan/scan_page.dart';
import 'package:prayer_times_tv/presentation/remote/pages/tvs/widgets/link_field.dart';
import 'package:prayer_times_tv/presentation/remote/pages/tvs/widgets/tv_tile.dart';

/// The phone's TV list in the page column: how to add a TV
/// (read the TV's code with the camera inside the app ([ScanPage]); or paste
/// it), how the last
/// attempt went, then each TV with its status. A linked TV opens its manage
/// screen; the list is asked again when that closes.
class TvsBody extends StatelessWidget {
  const TvsBody({required this.state, super.key});

  final TvsShownState state;

  String? get _message => switch (state.result) {
    LinkResultEnum.sent => strings.tvsSent(state.code),
    LinkResultEnum.badLink => strings.tvsBadLink,
    LinkResultEnum.offline => strings.tvsOffline,
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final TvsCubit cubit = context.read<TvsCubit>();
    final String? message = _message;
    return AppScaffold(
      title: strings.tvsTitle,
      onRefresh: state.busy ? null : cubit.refresh,
      refreshTip: strings.tvRefresh,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.panel),
        children: <Widget>[
          AppText(
            strings.tvsHowTo,
            style: const TextStyle(
              color: AppPalette.ink,
              fontSize: AppSizes.textBody,
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          if (state.canScan) ...<Widget>[
            AppButton(
              label: strings.tvsScan,
              size: AppButtonSizeEnum.touch,
              primary: true,
              onPressed: () async {
                if (state.busy) return;
                final String? code = await ScanPage.open(context);
                if (code != null) await cubit.link(code);
              },
            ),
            const SizedBox(height: AppSpacing.l),
          ],
          LinkField(busy: state.busy, onAdd: cubit.link),
          if (message != null) ...<Widget>[
            const SizedBox(height: AppSpacing.l),
            AppText(
              message,
              style: TextStyle(
                color: state.result == LinkResultEnum.sent
                    ? AppPalette.accent
                    : AppPalette.muted,
                fontSize: AppSizes.textBody,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.section),
          if (state.tvs.isEmpty)
            AppText(
              strings.tvsNone,
              style: const TextStyle(
                color: AppPalette.muted,
                fontSize: AppSizes.textBody,
              ),
            ),
          for (final LinkedTvReadModel tv in state.tvs)
            TvTile(
              tv: tv,
              busy: state.busy,
              onOpen: () async {
                await ManageTvPage.open(context, tv.tvId);
                await cubit.refresh();
              },
              onForget: () => cubit.forget(tv.tvId),
              onRename: (String name) => cubit.rename(tv.tvId, name),
            ),
        ],
      ),
    );
  }
}
