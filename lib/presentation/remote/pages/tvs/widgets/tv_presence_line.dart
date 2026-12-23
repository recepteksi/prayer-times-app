import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/remote/enums/tv_presence_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// Whether a linked TV is online (owner 2026-12-23), on the phone: online,
/// offline with when it was last seen, being checked ([busy]), or that it
/// could not be checked.
class TvPresenceLine extends StatelessWidget {
  const TvPresenceLine({required this.tv, required this.busy, super.key});

  final LinkedTvReadModel tv;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final TvPresenceEnum presence = tv.presenceAt(DateTime.now());
    final DateTime? seen = tv.seenAt?.toLocal();
    return AppText(
      switch (presence) {
        TvPresenceEnum.online => strings.tvOnline,
        TvPresenceEnum.offline when seen == null => strings.tvOffline,
        TvPresenceEnum.offline => strings.tvOfflineSince(
          DateCopy.moment(seen!),
        ),
        TvPresenceEnum.unknown when busy => strings.tvChecking,
        TvPresenceEnum.unknown => strings.tvNotChecked,
      },
      style: TextStyle(
        color: presence == TvPresenceEnum.online
            ? AppPalette.accent
            : AppPalette.muted,
        fontSize: AppSizes.textBody,
      ),
    );
  }
}
