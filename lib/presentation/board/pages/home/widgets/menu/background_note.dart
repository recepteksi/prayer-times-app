import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_download_read_model.dart';
import 'package:prayer_times_tv/domain/board/enums/board_message_enum.dart';
import 'package:prayer_times_tv/domain/board/read_models/board_message_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/board_message_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// The background picker's line under its title: the photo just chosen
/// (downloading, failed), else how many photos are on the device, else the
/// last action's message. Only this line is rebuilt as photos arrive.
class BackgroundNote extends StatelessWidget {
  const BackgroundNote({required this.cubit, super.key});

  final HomeCubit cubit;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<BackgroundDownloadReadModel?>(
        valueListenable: cubit.photos.download,
        builder: (_, BackgroundDownloadReadModel? d, _) => AppText(
          _text(d),
          style: TextStyle(
            color: AppPalette.accent,
            fontSize: AppSizes.textSmall,
          ),
        ),
      );

  String _text(BackgroundDownloadReadModel? d) {
    final HomeState s = cubit.state;
    final BoardMessageReadModel? m = s is HomeMenuState ? s.message : null;
    final bool choosing =
        m?.kind == BoardMessageEnum.backgroundDownloading ||
        m?.kind == BoardMessageEnum.backgroundFailed;
    if (d != null && !choosing) {
      if (d.running) return strings.backgroundsDownloading(d.done, d.total);
      return d.partly
          ? strings.backgroundsPartly(d.done, d.total)
          : strings.backgroundsReady(d.total);
    }
    return m == null ? CharConstants.empty : boardMessageCopy(m);
  }
}
