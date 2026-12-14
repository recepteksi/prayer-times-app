import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_images_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';

/// The chosen background photo, filling the whole screen (not the scaled
/// board canvas, so it has no bands): the upright crop on a screen taller
/// than wide, else the wide one, decoded at the screen's own size (a 1 GB TV
/// never holds a larger bitmap), and darkened by [AppPalette.photoShade].
/// Static: no animation, nothing to repaint.
class PhotoBackdrop extends StatelessWidget {
  const PhotoBackdrop(this.images, {super.key});

  final BackgroundImagesReadModel images;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      final bool upright = box.maxHeight > box.maxWidth;
      final double ratio = MediaQuery.devicePixelRatioOf(context);
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image(
            image: ResizeImage(
              MemoryImage(upright ? images.portrait : images.landscape),
              width: (box.maxWidth * ratio).round(),
              policy: ResizeImagePolicy.fit,
            ),
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
          const ColoredBox(color: AppPalette.photoShade),
        ],
      );
    },
  );
}
