import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_opacity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/board_message_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/quran/quran_title_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// The lines under a menu's title, shared by the TV panel and the phone
/// sheet: about the data and the version (settings), what is read and by
/// whom (Quran menu, reciters), or the voices hint; then the last action's
/// message. [titleOf] names the menu.
class MenuInfo extends StatelessWidget {
  const MenuInfo({required this.state, required this.quran, super.key});

  final HomeMenuState state;
  final QuranSessionInterface? quran;

  static String titleOf(BoardMenuEnum menu) => switch (menu) {
    BoardMenuEnum.readers => strings.quranReadersTitle,
    BoardMenuEnum.voices => strings.quranVoicesTitle,
    BoardMenuEnum.quran => strings.quranMenuTitle,
    _ => strings.settings,
  };

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      ..._lines(quran),
      if (state.message case final m?) ...<Widget>[
        const SizedBox(height: AppSpacing.xs),
        AppText(
          boardMessageCopy(m),
          style: TextStyle(
            color: AppPalette.accent,
            fontSize: AppSizes.textBody,
          ),
        ),
      ],
    ],
  );

  List<Widget> _lines(QuranSessionInterface? q) {
    const TextStyle first = TextStyle(
      color: AppPalette.muted,
      fontSize: AppSizes.textBody,
    );
    final TextStyle second = TextStyle(
      color: AppPalette.muted.withValues(alpha: AppOpacity.credit),
      fontSize: AppSizes.textSmall,
    );
    final String reciter =
        q?.playingReciter?.name(q.lang) ?? CharConstants.empty;
    return switch (state.menu) {
      BoardMenuEnum.voices when q != null => <Widget>[
        AppText(strings.voicesHint(reciter), style: first),
      ],
      BoardMenuEnum.quran || BoardMenuEnum.readers when q != null => <Widget>[
        AppText(
          <String>[
            quranTitleCopy(q.titleOf(q.player.rangeIndex.value)),
            reciter,
          ].where((String t) => t.isNotEmpty).join('  ·  '),
          style: first,
        ),
        const SizedBox(height: AppSpacing.xxs),
        AppText(strings.quranCredit, style: second),
      ],
      _ => <Widget>[
        AppText(switch (state.board.lastOfficialDate) {
          final DateTime last => strings.officialDataUntil(DateCopy.long(last)),
          null => strings.noOfficialData,
        }, style: first),
        const SizedBox(height: AppSpacing.xxs),
        AppText(
          state.board.device.version.isEmpty
              ? strings.source
              : '${strings.source}  ·  ${strings.appVersion(state.board.device.version)}',
          style: second,
        ),
      ],
    };
  }
}
