import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/remote/cubit/phones/phones_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_phone_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_font_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/remote/pages/phones/widgets/pair_qr_panel.dart';
import 'package:prayer_times_tv/presentation/remote/pages/phones/widgets/phone_row.dart';
import 'package:prayer_times_tv/presentation/remote/pages/phones/widgets/waiting_phone_panel.dart';

/// The phone screen on the board's 1280×720 canvas, scaled like the board:
/// the QR on the left; on the right the three steps, a phone waiting for
/// the owner (its code large, to compare with the phone in hand), then the
/// paired phones, then Back. While open it looks for new phones every
/// `RemoteRules.pairingCheck`, on the board's [clock]. The remote moves with
/// the arrows; the first button holds the focus.
class PhonesBody extends StatefulWidget {
  const PhonesBody({required this.state, required this.clock, super.key});

  final PhonesShownState state;
  final ValueListenable<DateTime> clock;

  @override
  State<PhonesBody> createState() => _PhonesBodyState();
}

class _PhonesBodyState extends State<PhonesBody> {
  static const double _left = 470;
  static const double _gap = 56;
  static const double _rowGap = 10;
  static const TextStyle _step = TextStyle(
    color: AppPalette.ink,
    fontSize: AppSizes.textBody,
  );

  DateTime _lastCheck = DateTime.fromMillisecondsSinceEpoch(
    ValueConstants.zero,
  );

  PhonesCubit get _cubit => context.read<PhonesCubit>();

  @override
  void initState() {
    super.initState();
    widget.clock.addListener(_tick);
  }

  @override
  void dispose() {
    widget.clock.removeListener(_tick);
    super.dispose();
  }

  void _tick() {
    final DateTime now = DateTime.now();
    if (now.difference(_lastCheck) < RemoteRules.pairingCheck) return;
    _lastCheck = now;
    _cubit.check(now);
  }

  @override
  Widget build(BuildContext context) {
    final PhonesShownState s = widget.state;
    final RemotePhoneReadModel? asking = s.waiting.firstOrNull;
    return Material(
      color: AppPalette.background,
      child: SafeArea(
        child: FittedBox(
          child: SizedBox(
            width: AppSizes.canvasWidth,
            height: AppSizes.canvasHeight,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.panelSide),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: _left,
                    child: PairQrPanel(state: s, onNewCode: _cubit.open),
                  ),
                  const SizedBox(width: _gap),
                  Expanded(
                    child: ListView(
                      children: <Widget>[
                        for (final String step in <String>[
                          strings.phonesStep1,
                          strings.phonesStep2,
                          strings.phonesStep3,
                        ])
                          AppText(step, style: _step),
                        const SizedBox(height: AppSpacing.panel),
                        if (asking != null)
                          WaitingPhonePanel(
                            phone: asking,
                            onAccept: () => _cubit.accept(asking.id),
                            onDecline: () => _cubit.decline(asking.id),
                          ),
                        AppText(
                          strings.phonesPaired,
                          style: const TextStyle(
                            color: AppPalette.ink,
                            fontSize: AppSizes.textNotice,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s),
                        if (s.phones.isEmpty)
                          AppText(
                            strings.phonesNone,
                            style: const TextStyle(
                              color: AppPalette.muted,
                              fontSize: AppSizes.textBody,
                            ),
                          ),
                        for (final RemotePhoneReadModel p in s.phones)
                          Padding(
                            padding: const EdgeInsets.only(bottom: _rowGap),
                            child: PhoneRow(
                              phone: p,
                              onRemove: () => _cubit.remove(p.id),
                            ),
                          ),
                        const SizedBox(height: AppSpacing.l),
                        AppButton(
                          label: strings.back,
                          onPressed: () => Navigator.of(context).pop(),
                          fontFamily: BoardFontEnum.standard.family,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
