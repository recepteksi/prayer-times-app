import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// The announcement, centred, in the largest of [sizes] that fits the room
/// it has (measured, so a short notice is huge and a long one still fits).
/// `AnnouncementRules` keeps a text short enough for the smallest size to
/// fit the board; it is never cut. No text: a quiet hint where to write one.
class AnnouncementText extends StatelessWidget {
  const AnnouncementText(this.text, {super.key});

  final String text;

  static const List<double> sizes = [76, 64, 54, 46, 40, 35, 31, 28];
  static const double _lineHeight = 1.25;

  TextStyle _style(double size) => TextStyle(
    color: AppPalette.ink,
    fontSize: size,
    height: _lineHeight,
    fontWeight: size > 50 ? FontWeight.w400 : FontWeight.w300,
  );

  double _fit(BoxConstraints box, TextStyle inherited, TextScaler scaler) {
    for (final double size in sizes) {
      final TextPainter p = TextPainter(
        text: TextSpan(text: text, style: inherited.merge(_style(size))),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout(maxWidth: box.maxWidth);
      final bool fits = p.height <= box.maxHeight;
      p.dispose();
      if (fits) return size;
    }
    return sizes.last;
  }

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) {
      return Center(
        child: AppText(
          strings.announcementNone,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppPalette.muted, fontSize: 30),
        ),
      );
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) => Center(
        child: AppText(
          text,
          textAlign: TextAlign.center,
          style: _style(
            _fit(
              box,
              DefaultTextStyle.of(context).style,
              MediaQuery.textScalerOf(context),
            ),
          ),
        ),
      ),
    );
  }
}
