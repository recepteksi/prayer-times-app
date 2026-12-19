import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// One choice of the phone's photo sheet: the [preview] (the night sky's
/// colours while there is none: the default, or a photo still loading),
/// its [name] under it (wrapped, never cut), ringed and ticked when
/// [chosen].
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    required this.name,
    required this.onTap,
    super.key,
    this.preview,
    this.chosen = false,
  });

  static const double _ratio = 16 / 9;
  static const double _radius = 10;
  static const double _ring = 3;
  static const int _cacheWidth = 480;

  final String name;
  final Uint8List? preview;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = preview;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(_radius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AspectRatio(
            aspectRatio: _ratio,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_radius),
                border: Border.all(
                  color: chosen ? AppPalette.accent : AppPalette.hairline,
                  width: chosen ? _ring : ValueConstants.oneDouble,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_radius),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    if (bytes == null)
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              AppPalette.panel,
                              AppPalette.mosque,
                            ],
                          ),
                        ),
                      )
                    else
                      Image.memory(
                        bytes,
                        fit: BoxFit.cover,
                        cacheWidth: _cacheWidth,
                        gaplessPlayback: true,
                      ),
                    if (chosen)
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xs),
                          child: Icon(
                            Icons.check_circle,
                            color: AppPalette.accent,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText(
            name,
            style: TextStyle(
              color: chosen ? AppPalette.accent : AppPalette.ink,
              fontSize: AppSizes.textSmall,
            ),
          ),
        ],
      ),
    );
  }
}
