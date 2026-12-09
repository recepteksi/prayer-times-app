import 'package:flutter/widgets.dart';

/// The board's text: every word on screen goes through it, so a change to
/// how text is drawn (a scaler, a default) is made once. The arguments are
/// `Text`'s own.
class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => Text(
    data,
    style: style,
    textAlign: textAlign,
    textDirection: textDirection,
    maxLines: maxLines,
    overflow: overflow,
    softWrap: softWrap,
    textScaler: textScaler,
  );
}
