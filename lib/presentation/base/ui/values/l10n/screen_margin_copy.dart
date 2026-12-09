import 'package:prayer_times_tv/domain/settings/enums/screen_margin_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// A screen-margin level's name in the menu.
String screenMarginCopy(ScreenMarginEnum margin) => switch (margin) {
  ScreenMarginEnum.none => strings.marginNone,
  ScreenMarginEnum.small => strings.marginSmall,
  ScreenMarginEnum.medium => strings.marginMedium,
  ScreenMarginEnum.large => strings.marginLarge,
};
