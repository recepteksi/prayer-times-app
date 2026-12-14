import 'package:prayer_times_tv/domain/background/enums/background_category_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// A background photo group's heading in the picker.
String backgroundCategoryCopy(BackgroundCategoryEnum category) =>
    switch (category) {
      BackgroundCategoryEnum.mosque => strings.backgroundMosques,
      BackgroundCategoryEnum.interior => strings.backgroundInteriors,
      BackgroundCategoryEnum.nature => strings.backgroundNature,
      BackgroundCategoryEnum.haram => strings.backgroundHaram,
      BackgroundCategoryEnum.other => strings.backgroundOther,
    };
