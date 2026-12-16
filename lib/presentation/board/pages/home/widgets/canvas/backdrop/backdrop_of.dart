import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/settings/enums/screen_design_enum.dart';

/// Background per design: where the mosque stands and how large, or none.
/// [upright]: the screen of an upright phone (and the system bar [inset] at
/// its bottom). There the mosque stands on the times' tiles: their height on
/// the 720-wide canvas, above the dots and tabs ([_phoneBars]); the result is on
/// a canvas 1280 tall, as `SkyLayer` expects. [portrait] alone is an upright
/// window without the phone layout.
({double horizonY, double mosqueScale}) backdropOf(
  ScreenDesignEnum d, {
  bool portrait = false,
  Size? upright,
  double inset = 0,
}) {
  if (!portrait) {
    return switch (d) {
      ScreenDesignEnum.classic => (horizonY: 492, mosqueScale: 1),
      ScreenDesignEnum.clock => (horizonY: 560, mosqueScale: .7),
      _ => (horizonY: 720, mosqueScale: 0),
    };
  }
  final (double tiles, double scale) = switch (d) {
    ScreenDesignEnum.classic => (476, .7),
    ScreenDesignEnum.clock => (448, .62),
    _ => (0, 0),
  };
  if (scale == 0) return (horizonY: 1280, mosqueScale: 0);
  if (upright == null || upright.isEmpty) {
    return (horizonY: 1280 - tiles, mosqueScale: scale);
  }
  final double bars = _phoneBars + inset;
  final double k = math.min(
    upright.width / 720,
    (upright.height - bars - _phoneTop) / 1126,
  );
  return (
    horizonY: (upright.height - bars - tiles * k) * 1280 / upright.height,
    mosqueScale: scale,
  );
}

const double _phoneBars = 84;
const double _phoneTop = 48;
