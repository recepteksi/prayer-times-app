import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_passage_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// Arabic original (if any), translation and reference, centred, at the
/// largest size that fills its box (never scrolls). [textSize] is the design's
/// nominal size; the text grows up to [maxGrow]× it when there is room, and
/// shrinks only when a passage is too long for its box. The Arabic is shown
/// only when it still leaves the translation at least [textSize].
///
/// [_cache]: Fitted sizes of recent passages (the board rebuilds once a minute).
/// [_height]: Height of `text` exactly as a [Text] here draws it (same inherited font, scale,
/// locale and line-height behaviour; without the locale a hadith measured 6 px short and was cut).
/// [_fit]: Largest size in [minSize, textSize × maxGrow] whose block fits `w`×`h`.
class PassageView extends StatelessWidget {
  const PassageView(this.passage, {super.key, required this.textSize});

  final DailyPassageReadModel passage;
  final double textSize;

  static const maxGrow = 1.7, minSize = 10.0;

  static TextStyle _textStyle(double s) => TextStyle(
    color: AppPalette.ink.withValues(alpha: .92),
    fontSize: s,
    height: 1.4,
    fontWeight: FontWeight.w300,
  );
  static TextStyle _arabicStyle(double s) =>
      TextStyle(color: AppPalette.ink, fontSize: s * 1.2, height: 1.7);
  static TextStyle _refStyle(double s) =>
      TextStyle(color: AppPalette.muted, fontSize: s * .62, letterSpacing: .3);
  static double _gap(double s) => s * .4;

  static final _cache = <String, (double, bool)>{};

  static double _height(
    BuildContext context,
    String text,
    TextStyle style,
    double width, {
    TextDirection dir = TextDirection.ltr,
  }) {
    final DefaultTextStyle inherited = DefaultTextStyle.of(context);
    final tp = TextPainter(
      text: TextSpan(text: text, style: inherited.style.merge(style)),
      textAlign: TextAlign.center,
      textDirection: dir,
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      textWidthBasis: inherited.textWidthBasis,
      textHeightBehavior:
          inherited.textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context),
    )..layout(maxWidth: width);
    final h = tp.height;
    tp.dispose();
    return h;
  }

  double _total(
    BuildContext context,
    double s,
    double w, {
    required bool arabic,
  }) {
    final p = passage;
    var h = _height(context, '“${p.text}”', _textStyle(s), w);
    if (p.reference.isNotEmpty) {
      h += _gap(s) + _height(context, p.reference, _refStyle(s), w);
    }
    if (arabic) {
      h +=
          _gap(s) +
          _height(
            context,
            p.arabic!,
            _arabicStyle(s),
            w,
            dir: TextDirection.rtl,
          );
    }
    return h;
  }

  double _fit(
    BuildContext context,
    double w,
    double h, {
    required bool arabic,
  }) {
    var lo = minSize, hi = textSize * maxGrow;
    if (_total(context, hi, w, arabic: arabic) <= h) return hi;
    for (var i = 0; i < 12; i++) {
      final mid = (lo + hi) / 2;
      if (_total(context, mid, w, arabic: arabic) <= h) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  (double, bool) _layout(BuildContext context, double w, double h) {
    final font =
        DefaultTextStyle.of(context).style.fontFamily ?? CharConstants.empty;
    final key =
        '${passage.text.hashCode}|${passage.reference}|$w|$h|$textSize|$font';
    final hit = _cache[key];
    if (hit != null) return hit;
    var result = (_fit(context, w, h, arabic: false), false);
    if (passage.arabic != null) {
      final s = _fit(context, w, h, arabic: true);
      if (s >= textSize || s >= result.$1) result = (s, true);
    }
    if (_cache.length > 16) _cache.clear();
    return _cache[key] = result;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final p = passage;
      final (s, withArabic) = _layout(context, box.maxWidth, box.maxHeight);
      return ClipRect(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (withArabic) ...[
              AppText(
                p.arabic!,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: _arabicStyle(s),
              ),
              SizedBox(height: _gap(s)),
            ],
            AppText(
              '“${p.text}”',
              textAlign: TextAlign.center,
              style: _textStyle(s),
            ),
            if (p.reference.isNotEmpty) ...[
              SizedBox(height: _gap(s)),
              AppText(
                p.reference,
                textAlign: TextAlign.center,
                style: _refStyle(s),
              ),
            ],
          ],
        ),
      );
    },
  );
}
