import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/screen_design_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/notice/app_pill.dart';

/// At the top for a moment after a design change: the design's name, its place in the
/// mode ("3/7") and, when there is a Quran mode ([withModes]), how to reach
/// the other mode.
class DesignNamePill extends StatelessWidget {
  const DesignNamePill({
    required this.design,
    required this.withModes,
    super.key,
  });

  final ScreenDesignEnum design;
  final bool withModes;

  @override
  Widget build(BuildContext context) {
    final List<ScreenDesignEnum> all = SettingsRules.modeDesigns(design);
    final String modes = design.isQuran
        ? strings.hintToTimes
        : strings.hintToQuran;
    return Positioned(
      left: ValueConstants.zeroDouble,
      right: ValueConstants.zeroDouble,
      top: AppSpacing.l,
      child: Center(
        child: AppPill(
          icon: Icons.dashboard_outlined,
          text:
              '${strings.screenDesign(screenDesignCopy(design))}  (${all.indexOf(design) + 1}/${all.length})'
              '${withModes ? '   ·   $modes' : CharConstants.empty}',
          solid: true,
        ),
      ),
    );
  }
}
