import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_phone_read_model.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_font_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// A paired phone: its code and the day it was paired, and a button that
/// takes it off this TV.
class PhoneRow extends StatelessWidget {
  const PhoneRow({required this.phone, required this.onRemove, super.key});

  final RemotePhoneReadModel phone;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Expanded(
        child: AppText(
          '${strings.phoneCode(phone.code)} · ${DateCopy.long(phone.since.toLocal())}',
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: AppSizes.textBody,
          ),
        ),
      ),
      const SizedBox(width: AppSpacing.l),
      AppButton(
        label: strings.phoneRemove,
        onPressed: onRemove,
        fontFamily: BoardFontEnum.standard.family,
      ),
    ],
  );
}
