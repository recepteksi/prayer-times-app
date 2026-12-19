import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/announcement/announcement_cubit.dart';
import 'package:prayer_times_tv/domain/announcement/rules/announcement_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_radii.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// The right side of the editor: with phones on, a QR code of the phone page,
/// the address and code to type instead, and how soon a phone's change
/// shows; with phones off, what turning them on does.
class PhoneLinkPanel extends StatelessWidget {
  const PhoneLinkPanel({required this.state, super.key});

  final AnnouncementEditState state;

  static const double _qr = 250;
  static const double _codeSize = 34;
  static const double _codeSpacing = 4;
  static const double _noteHeight = 1.35;

  static const TextStyle _note = TextStyle(
    color: AppPalette.muted,
    fontSize: AppSizes.textBody,
    height: _noteHeight,
  );

  @override
  Widget build(BuildContext context) {
    if (!state.phones) {
      return AppText(strings.announcementPhonesOff, style: _note);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        AppText(
          strings.announcementScan,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: AppSizes.textNotice,
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        Container(
          padding: const EdgeInsets.all(AppSpacing.m),
          decoration: BoxDecoration(
            color: AppPalette.white,
            borderRadius: BorderRadius.circular(AppRadii.button),
          ),
          child: QrImageView(
            data: state.link,
            size: _qr,
            padding: EdgeInsets.zero,
            backgroundColor: AppPalette.white,
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        AppText(state.link, textAlign: TextAlign.center, style: _note),
        const SizedBox(height: AppSpacing.s),
        AppText(
          strings.announcementCode(AnnouncementRules.spaced(state.code)),
          style: TextStyle(
            color: AppPalette.accent,
            fontSize: _codeSize,
            letterSpacing: _codeSpacing,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        AppText(
          strings.announcementPhoneNote(AnnouncementRules.checkEvery.inMinutes),
          textAlign: TextAlign.center,
          style: _note,
        ),
        if (state.pending) ...<Widget>[
          const SizedBox(height: AppSpacing.s),
          AppText(
            strings.announcementWaiting,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppPalette.accent,
              fontSize: _note.fontSize,
            ),
          ),
        ],
      ],
    );
  }
}
