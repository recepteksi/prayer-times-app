import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_phone_read_model.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_font_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// A phone that asked to be paired: its code large, in the accent colour, to
/// compare with the code on the phone in hand, and Decline before Accept (the
/// safe answer comes first under the cursor).
class WaitingPhonePanel extends StatelessWidget {
  const WaitingPhonePanel({
    required this.phone,
    required this.onAccept,
    required this.onDecline,
    super.key,
  });

  static const double _code = 56;
  static const double _letters = 6;

  final RemotePhoneReadModel phone;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.panel),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.panel,
        border: Border.all(color: AppPalette.accent),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.panel),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppText(
              strings.phonesWaiting,
              style: const TextStyle(
                color: AppPalette.ink,
                fontSize: AppSizes.textNotice,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            AppText(
              phone.code,
              style: TextStyle(
                color: AppPalette.accent,
                fontSize: _code,
                fontWeight: FontWeight.w600,
                letterSpacing: _letters,
              ),
            ),
            AppText(
              strings.phonesStep3,
              style: const TextStyle(
                color: AppPalette.muted,
                fontSize: AppSizes.textBody,
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    label: strings.phoneDecline,
                    onPressed: onDecline,
                    fontFamily: BoardFontEnum.standard.family,
                  ),
                ),
                const SizedBox(width: AppSpacing.l),
                Expanded(
                  child: AppButton(
                    label: strings.phoneAccept,
                    onPressed: onAccept,
                    fontFamily: BoardFontEnum.standard.family,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
