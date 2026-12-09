import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// The only widgets that rebuild every second.
class Seconds extends StatelessWidget {
  const Seconds(this.clock, {super.key, required this.size});

  final ValueListenable<DateTime> clock;
  final double size;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ValueListenableBuilder<DateTime>(
      valueListenable: clock,
      builder: (_, now, _) => AppText(
        DateCopy.two(now.second),
        style: TextStyle(
          color: AppPalette.muted,
          fontSize: size,
          fontWeight: FontWeight.w300,
          fontFeatures: AppPalette.tabular,
        ),
      ),
    ),
  );
}
