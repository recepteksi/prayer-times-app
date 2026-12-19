import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_images_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/backdrop/photo_backdrop.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/frame/home_keys.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/menu/home_menu_items.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_layout.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/phone/phone_menu_sheet.dart';

/// Where the scaled board ([stage]) sits. On touch: the sky or [photo] fills
/// the screen, the board lies between the system bars in the phone layout
/// (tabs, dots, player bar) and an open menu is a bottom sheet (`HomeKeys.back`: one
/// level up). Otherwise (a TV, a Mac, a desktop browser): the photo behind,
/// the board inside the chosen margin — or, in a phone's browser app
/// ([mobile]), inside the screen's own insets.
class BoardFrame extends StatelessWidget {
  const BoardFrame({
    required this.cubit,
    required this.state,
    required this.stage,
    required this.sky,
    required this.photo,
    required this.keys,
    required this.items,
    required this.touch,
    required this.mobile,
    required this.portrait,
    required this.quranScreen,
    super.key,
  });

  final HomeCubit cubit;
  final HomeState state;
  final Widget stage;
  final Widget sky;
  final BackgroundImagesReadModel? photo;
  final HomeKeys keys;
  final HomeMenuItems? items;
  final bool touch;
  final bool mobile;
  final bool portrait;
  final bool quranScreen;

  @override
  Widget build(BuildContext context) {
    final BoardSettingsReadModel s = state.board.settings;
    final BackgroundImagesReadModel? shown = photo;
    final HomeState st = state;
    final HomeMenuState? menu = st is HomeMenuState ? st : null;
    final HomeMenuItems? rows = items;
    if (!touch) {
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (shown != null) PhotoBackdrop(shown),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) => Padding(
              padding: mobile
                  ? MediaQuery.viewPaddingOf(context)
                  : EdgeInsets.symmetric(
                      horizontal: c.maxWidth * s.margin.fraction,
                      vertical: c.maxHeight * s.margin.fraction,
                    ),
              child: stage,
            ),
          ),
        ],
      );
    }
    return Stack(
      children: <Widget>[
        Positioned.fill(child: shown == null ? sky : PhotoBackdrop(shown)),
        SafeArea(
          child: PhoneLayout(
            cubit: cubit,
            board: stage,
            design: s.design,
            menuOpen: menu != null,
            portrait: portrait,
            player: quranScreen ? cubit.quran?.player : null,
          ),
        ),
        if (menu != null && rows != null)
          Positioned.fill(
            child: PhoneMenuSheet(
              state: menu,
              cubit: cubit,
              items: rows,
              onBack: menu.menu.parent == null
                  ? null
                  : () => keys.back(menu.menu),
            ),
          ),
      ],
    );
  }
}
