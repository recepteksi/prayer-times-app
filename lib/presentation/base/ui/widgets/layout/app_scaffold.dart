import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/buttons/app_icon_button.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';

/// A touch page in the board's colours: a top bar with the [title], a back
/// arrow and an optional refresh button ([onRefresh], named [refreshTip];
/// ignored while null), and the [body] in one centred column at most
/// [AppSizes.pageWidth] wide (a tablet or a desktop window).
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.title,
    required this.body,
    super.key,
    this.onRefresh,
    this.refreshTip,
  });

  final String title;
  final Widget body;
  final VoidCallback? onRefresh;
  final String? refreshTip;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? refresh = onRefresh;
    final String? tip = refreshTip;
    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        backgroundColor: AppPalette.background,
        foregroundColor: AppPalette.ink,
        title: AppText(title),
        actions: <Widget>[
          if (tip != null)
            AppIconButton(
              icon: Icons.refresh,
              tooltip: tip,
              size: AppSizes.iconMode,
              onPressed: () => refresh?.call(),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
            child: body,
          ),
        ),
      ),
    );
  }
}
