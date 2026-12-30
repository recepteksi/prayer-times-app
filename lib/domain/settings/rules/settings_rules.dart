import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';

/// Moving through a menu's choices: [cycle] gives the value `step` places
/// after `current` in `all`, wrapping round; [modeDesigns] are the designs ◂ ▸
/// cycle through — the times designs or the Quran ones, as `current` is; the
/// announcement screen only when `announcement` (there is one to show), never
/// one that is only a slide.
abstract final class SettingsRules {
  static T cycle<T>(List<T> all, T current, int step) =>
      all[(all.indexOf(current) + step) % all.length];

  static List<ScreenDesignEnum> modeDesigns(
    ScreenDesignEnum current, {
    bool announcement = false,
  }) => <ScreenDesignEnum>[
    for (final ScreenDesignEnum d in ScreenDesignEnum.values)
      if (d.isQuran == current.isQuran &&
          !d.slideOnly &&
          (announcement || d != ScreenDesignEnum.announcement))
        d,
  ];
}
