import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/clock/countdown_inline.dart';

/// "AKŞAM VAKTİNE  01:12:05" on one line.
Widget inlineCountdown(Board b, {double size = 22, bool center = false}) =>
    center
    ? Center(child: CountdownInline(b, size: size))
    : CountdownInline(b, size: size);
