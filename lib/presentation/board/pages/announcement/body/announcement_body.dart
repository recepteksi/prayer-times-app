import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/announcement/announcement_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/announcement/rules/announcement_rules.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_font_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/announcement/widgets/announcement_field.dart';

/// The editor on the board's 1280×720 canvas, scaled to the screen like the
/// board: the text box and its buttons on the left, a note on the right that
/// paired phones can write it too. The remote moves with ▲ ▼ (the box hands ▼ to the first button);
/// a new announcement starts in the box (the keyboard opens), an existing
/// one on "save". Save and remove go back to the board; Back leaves without
/// saving.
class AnnouncementBody extends StatefulWidget {
  const AnnouncementBody({required this.state, super.key});

  final AnnouncementEditState state;

  @override
  State<AnnouncementBody> createState() => _AnnouncementBodyState();
}

class _AnnouncementBodyState extends State<AnnouncementBody> {
  static const double _left = 760;
  static const double _gap = 60;
  static const double _rowGap = 10;

  late final TextEditingController _text = TextEditingController(
    text: widget.state.text,
  );
  final FocusNode _field = FocusNode();
  final FocusNode _first = FocusNode();

  AnnouncementCubit get _cubit => context.read<AnnouncementCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      (widget.state.text.isEmpty ? _field : _first).requestFocus();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _field.dispose();
    _first.dispose();
    super.dispose();
  }

  void _thenLeave(VoidCallback act) {
    act();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AnnouncementEditState s = widget.state;
    final List<(String, VoidCallback)> rows = <(String, VoidCallback)>[
      (
        strings.announcementSave,
        () => _thenLeave(() => _cubit.save(_text.text)),
      ),
      if (s.text.isNotEmpty)
        (strings.announcementRemove, () => _thenLeave(_cubit.remove)),
      (strings.back, () => Navigator.of(context).pop()),
    ];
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        AppText(
                          strings.designAnnouncement,
                          style: const TextStyle(
                            color: AppPalette.ink,
                            fontSize: AppSizes.textTitle,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s),
                        AppText(
                          strings.announcementLimit(
                            AnnouncementRules.maxLines,
                            AnnouncementRules.maxLength,
                          ),
                          style: const TextStyle(
                            color: AppPalette.muted,
                            fontSize: AppSizes.textBody,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.l),
                        AnnouncementField(
                          controller: _text,
                          focusNode: _field,
                          onDown: _first.requestFocus,
                        ),
                        const SizedBox(height: AppSpacing.s),
                        for (final (int i, (String label, VoidCallback act))
                            in rows.indexed)
                          Padding(
                            padding: const EdgeInsets.only(bottom: _rowGap),
                            child: AppButton(
                              label: label,
                              focusNode: i == ValueConstants.zero
                                  ? _first
                                  : null,
                              onPressed: act,
                              fontFamily: BoardFontEnum.standard.family,
                              primary: i == ValueConstants.zero,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: _gap),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xl),
                      child: AppText(
                        strings.announcementPhoneNote,
                        style: const TextStyle(
                          color: AppPalette.muted,
                          fontSize: AppSizes.textBody,
                        ),
                      ),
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
