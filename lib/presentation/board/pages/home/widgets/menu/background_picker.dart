import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/background/enums/background_category_enum.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/background_category_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/background_note.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/choice_picker.dart';

/// The background picker: the default sky first, then the site's photos by
/// group, each with its preview (fetched as the picker opens, then kept on
/// the device) and credit, and last "update photos" and "delete downloaded
/// backgrounds". Every photo is downloaded at full size while it is open
/// ([BackgroundNote] counts them). The
/// grid is rebuilt when the photo list arrives; previews fill in as they
/// come.
class BackgroundPicker extends StatelessWidget {
  const BackgroundPicker({
    required this.cubit,
    required this.language,
    required this.columns,
    super.key,
    this.touch = false,
    this.onExit,
  });

  final HomeCubit cubit;
  final BoardLanguageEnum language;
  final int columns;
  final bool touch;
  final VoidCallback? onExit;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<List<BackgroundOptionReadModel>>(
        valueListenable: cubit.photoChoices,
        builder: (_, List<BackgroundOptionReadModel> choices, _) =>
            ValueListenableBuilder<Map<String, Uint8List>>(
              valueListenable: cubit.photoPreviews,
              builder: (_, Map<String, Uint8List> previews, _) =>
                  _grid(choices, previews),
            ),
      );

  Widget _grid(
    List<BackgroundOptionReadModel> choices,
    Map<String, Uint8List> previews,
  ) {
    final List<BackgroundOptionReadModel> ordered = <BackgroundOptionReadModel>[
      for (final BackgroundCategoryEnum c in BackgroundCategoryEnum.values)
        ...choices.where((BackgroundOptionReadModel o) => o.category == c),
    ];
    final String current = cubit.state.board.settings.background;
    final int chosen = ordered.indexWhere(
      (BackgroundOptionReadModel o) => o.id == current,
    );
    String name(BackgroundOptionReadModel o) =>
        language == BoardLanguageEnum.tr ? o.nameTr : o.nameEn;
    return ChoicePicker(
      key: ValueKey<int>(ordered.length),
      title: strings.backgroundsTitle,
      sections: <(String, List<String>)>[
        (strings.backgroundDefault, <String>[strings.backgroundSky]),
        if (ordered.isEmpty) (strings.backgroundPhoto, const <String>[]),
        for (final BackgroundCategoryEnum c in BackgroundCategoryEnum.values)
          if (ordered.any((BackgroundOptionReadModel o) => o.category == c))
            (
              backgroundCategoryCopy(c),
              <String>[
                for (final BackgroundOptionReadModel o in ordered)
                  if (o.category == c) name(o),
              ],
            ),
        (
          strings.backgroundManage,
          <String>[strings.backgroundsUpdate, strings.backgroundsClear],
        ),
      ],
      emptyNote: strings.backgroundsLoading,
      note: BackgroundNote(cubit: cubit),
      columns: columns,
      initial: chosen < ValueConstants.zero
          ? ValueConstants.zero
          : chosen + ValueConstants.one,
      pictureOf: (int i) {
        final int at = i - ValueConstants.one;
        if (at < ValueConstants.zero || at >= ordered.length) return null;
        final BackgroundOptionReadModel o = ordered[at];
        return (preview: previews[o.id], caption: o.credit);
      },
      onPicked: (int i) {
        final int at = i - ValueConstants.one;
        if (i == ValueConstants.zero) {
          cubit.pickBackground(null);
        } else if (at < ordered.length) {
          cubit.pickBackground(ordered[at]);
        } else if (at == ordered.length) {
          cubit.updateBackgrounds();
        } else {
          cubit.clearBackgrounds();
        }
      },
      onClose: () => cubit.showMenu(BoardMenuEnum.settings),
      touch: touch,
      onExit: onExit,
    );
  }
}
