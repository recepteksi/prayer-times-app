import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/remote/cubit/phones/phones_cubit.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_font_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// The pairing half of the phone screen: the title, the QR on white (or why
/// there is none: still being made, the TV offline, the code expired), how
/// long it works, a button for a new code (it holds the focus when the screen
/// opens) and the promise that the link is private.
class PairQrPanel extends StatefulWidget {
  const PairQrPanel({required this.state, required this.onNewCode, super.key});

  final PhonesShownState state;
  final VoidCallback onNewCode;

  @override
  State<PairQrPanel> createState() => _PairQrPanelState();
}

class _PairQrPanelState extends State<PairQrPanel> {
  static const double _qr = 240;
  static const double _quiet = 12;

  final FocusNode _button = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _button.requestFocus();
    });
  }

  @override
  void dispose() {
    _button.dispose();
    super.dispose();
  }

  static const TextStyle _muted = TextStyle(
    color: AppPalette.muted,
    fontSize: AppSizes.textBody,
  );

  @override
  Widget build(BuildContext context) {
    final PhonesShownState s = widget.state;
    final String? link = s.link;
    final String? why = s.offline
        ? strings.phonesOffline
        : s.expired
        ? strings.phonesExpired
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppText(
          strings.phonesTitle,
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: AppSizes.textTitle,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        SizedBox(
          width: _qr,
          height: _qr,
          child: link != null && why == null
              ? ColoredBox(
                  color: AppPalette.white,
                  child: Padding(
                    padding: const EdgeInsets.all(_quiet),
                    child: QrImageView(data: link, padding: EdgeInsets.zero),
                  ),
                )
              : DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppPalette.muted),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.l),
                      child: AppText(why ?? strings.loadingList, style: _muted),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: AppSpacing.s),
        if (link != null && why == null)
          AppText(
            strings.phonesExpires(RemoteRules.pairFor.inMinutes),
            style: _muted,
          ),
        const SizedBox(height: AppSpacing.s),
        AppButton(
          label: strings.phonesNewCode,
          focusNode: _button,
          onPressed: widget.onNewCode,
          fontFamily: BoardFontEnum.standard.family,
        ),
        const SizedBox(height: AppSpacing.l),
        AppText(strings.phonesSecure, style: _muted),
      ],
    );
  }
}
