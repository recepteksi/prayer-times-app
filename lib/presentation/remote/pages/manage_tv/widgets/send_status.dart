import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/remote/cubit/manage_tv/manage_tv_cubit.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/enums/tv_presence_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/remote/pages/tvs/widgets/tv_presence_line.dart';

/// Where the last change is: not sent (no internet), sent and waiting for
/// the TV, or done on the TV (or that the TV removed this phone); and
/// whether the TV is online: offline with when it was last seen and what that
/// can mean.
class SendStatus extends StatelessWidget {
  const SendStatus({required this.state, super.key});

  final ManageTvShownState state;

  @override
  Widget build(BuildContext context) {
    final LinkedTvReadModel? tv = state.tv;
    final bool linked = tv?.status == LinkedTvStatusEnum.linked;
    final bool offline =
        tv?.presenceAt(DateTime.now()) == TvPresenceEnum.offline;
    final (String text, bool done) = tv?.status == LinkedTvStatusEnum.removed
        ? (strings.tvRemoved, false)
        : state.failed
        ? (strings.tvSendFailed, false)
        : tv != null && tv.busy
        ? (strings.tvBusy, false)
        : tv?.checkedAt == null
        ? (strings.tvNeverHeard, false)
        : (strings.manageDone, true);
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppPalette.hairline)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppText(
                state.refreshing ? strings.tvAsking : text,
                style: TextStyle(
                  color: done ? AppPalette.accent : AppPalette.ink,
                  fontSize: AppSizes.textBody,
                ),
              ),
              if (tv != null && linked)
                TvPresenceLine(tv: tv, busy: state.refreshing),
              if (linked && offline)
                AppText(
                  strings.tvOfflineWhy,
                  style: const TextStyle(
                    color: AppPalette.muted,
                    fontSize: AppSizes.textSmall,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
