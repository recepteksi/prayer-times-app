import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';

/// Moving through a menu's choices: [cycle] gives the value `step` places
/// after `current` in `all`, wrapping round; [modeDesigns] are the designs the settings' design row
/// cycle through — the times designs or the Quran ones, as `current` is.
abstract final class SettingsRules {
  static T cycle<T>(List<T> all, T current, int step) =>
      all[(all.indexOf(current) + step) % all.length];

  static List<ScreenDesignEnum> modeDesigns(ScreenDesignEnum current) =>
      <ScreenDesignEnum>[
        for (final ScreenDesignEnum d in ScreenDesignEnum.values)
          if (d.isQuran == current.isQuran) d,
      ];
}
