import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_opacity.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// A picture choice for the remote and the finger: the [preview] (a quiet
/// box until it has arrived), then [label] and a small [caption] (the
/// photo's credit). Like `AppButton`, it turns the accent colour while
/// focused and is never disabled.
class AppPreviewButton extends StatelessWidget {
  const AppPreviewButton({
    required this.label,
    required this.caption,
    required this.preview,
    required this.onPressed,
    super.key,
    this.focusNode,
  });

  static const double _ratio = 16 / 9;
  static const double _radius = 10;
  static const int _decodeWidth = 480;

  final String label;
  final String caption;
  final Uint8List? preview;
  final VoidCallback onPressed;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = preview;
    return TextButton(
      focusNode: focusNode,
      onPressed: onPressed,
      style: ButtonStyle(
        padding: const WidgetStatePropertyAll<EdgeInsets>(
          EdgeInsets.all(AppSpacing.xs),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius)),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) => s.contains(WidgetState.focused)
              ? AppPalette.accent
              : AppPalette.white.withValues(alpha: AppOpacity.fill),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) => s.contains(WidgetState.focused)
              ? AppPalette.focusInk
              : AppPalette.ink,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(_radius),
            child: AspectRatio(
              aspectRatio: _ratio,
              child: bytes == null
                  ? ColoredBox(
                      color: AppPalette.white.withValues(
                        alpha: AppOpacity.pillFill,
                      ),
                    )
                  : Image.memory(
                      bytes,
                      fit: BoxFit.cover,
                      cacheWidth: _decodeWidth,
                      gaplessPlayback: true,
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText(
            label,
            maxLines: ValueConstants.one,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: AppSizes.textBody,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (caption.isNotEmpty)
            AppText(
              caption,
              maxLines: ValueConstants.one,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: AppSizes.textSmall),
            ),
        ],
      ),
    );
  }
}
