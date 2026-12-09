import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';

/// Phones and tablets: one dot per design of the current mode, the shown one
/// in the accent — the board is swiped sideways like home-screen pages (the
/// remote's ◂ ▸). Tapping a dot's row steps on as well ([onStep]).
class DesignDots extends StatelessWidget {
  const DesignDots({required this.design, required this.onStep, super.key});

  static const double _dot = 7;
  static const double _gap = 5;

  final ScreenDesignEnum design;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final List<ScreenDesignEnum> all = SettingsRules.modeDesigns(design);
    if (all.length < ValueConstants.two) {
      return const SizedBox(height: AppSpacing.s);
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onStep(ValueConstants.one),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (final ScreenDesignEnum d in all)
              Container(
                width: _dot,
                height: _dot,
                margin: const EdgeInsets.symmetric(
                  horizontal: _gap / ValueConstants.two,
                ),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: d == design ? AppPalette.accent : AppPalette.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
