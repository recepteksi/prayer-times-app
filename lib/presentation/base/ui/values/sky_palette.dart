import 'package:flutter/painting.dart';
import 'package:prayer_times_tv/domain/board/enums/sky_phase_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';

/// The sky behind the board for a part of the day: gradient [top] and
/// [bottom], the [glow] at the horizon and how strongly stars show
/// ([starAlpha]). [of] gives it in the current colour theme.
final class SkyPalette {
  const SkyPalette(this.top, this.bottom, this.glow, this.starAlpha);

  final Color top;
  final Color bottom;
  final Color glow;
  final double starAlpha;

  static SkyPalette of(SkyPhaseEnum phase) {
    final SkyPalette b = switch (phase) {
      SkyPhaseEnum.night => const SkyPalette(
        Color(0xFF05080F),
        Color(0xFF0D1830),
        Color(0x00000000),
        1,
      ),
      SkyPhaseEnum.dawn => const SkyPalette(
        Color(0xFF0A1226),
        Color(0xFF2A2440),
        Color(0x55C98B5B),
        .35,
      ),
      SkyPhaseEnum.day => const SkyPalette(
        Color(0xFF0B1A33),
        Color(0xFF1C3A5E),
        Color(0x226E9CC8),
        0,
      ),
      SkyPhaseEnum.dusk => const SkyPalette(
        Color(0xFF080D1D),
        Color(0xFF2B2038),
        Color(0x66C0794E),
        .5,
      ),
    };
    return SkyPalette(
      AppPalette.tinted(b.top),
      AppPalette.tinted(b.bottom),
      b.glow,
      b.starAlpha,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SkyPalette &&
      other.top == top &&
      other.bottom == bottom &&
      other.glow == glow &&
      other.starAlpha == starAlpha;

  @override
  int get hashCode => Object.hash(top, bottom, glow, starAlpha);
}
