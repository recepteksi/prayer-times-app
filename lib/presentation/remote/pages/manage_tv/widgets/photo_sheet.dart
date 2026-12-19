import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/background/enums/background_category_enum.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_sizes.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/background_category_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/photo_grid.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/photo_tile.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/sheet_heading.dart';

/// The TV's background, chosen on the phone by its picture (owner
/// 2026-12-19: "there should be photos"): the default sky first, then the
/// site's photos by group, each preview filling in as it arrives (`preview`
/// keeps it on the phone). [pick] gives the chosen id (empty: the sky), or
/// null when the sheet is closed.
class PhotoSheet extends StatefulWidget {
  const PhotoSheet({
    required this.options,
    required this.current,
    required this.preview,
    required this.english,
    super.key,
  });

  static const double _wide = 600;
  static const int _phoneColumns = 2;
  static const int _wideColumns = 3;

  final List<BackgroundOptionReadModel> options;
  final String current;
  final Future<Uint8List?> Function(BackgroundOptionReadModel option) preview;
  final bool english;

  static Future<String?> pick(
    BuildContext context, {
    required List<BackgroundOptionReadModel> options,
    required String current,
    required Future<Uint8List?> Function(BackgroundOptionReadModel) preview,
    required bool english,
  }) => showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppPalette.panel,
    isScrollControlled: true,
    builder: (_) => PhotoSheet(
      options: options,
      current: current,
      preview: preview,
      english: english,
    ),
  );

  @override
  State<PhotoSheet> createState() => _PhotoSheetState();
}

class _PhotoSheetState extends State<PhotoSheet> {
  final Map<String, Uint8List> _previews = <String, Uint8List>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    for (final BackgroundOptionReadModel o in widget.options) {
      final Uint8List? bytes = await widget.preview(o);
      if (!mounted) return;
      if (bytes != null) setState(() => _previews[o.id] = bytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final int columns = size.width >= PhotoSheet._wide
        ? PhotoSheet._wideColumns
        : PhotoSheet._phoneColumns;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: size.height * AppSizes.sheetHeight,
        ),
        child: CustomScrollView(
          shrinkWrap: true,
          slivers: <Widget>[
            SheetHeading(strings.backgroundsTitle, top: true),
            SheetHeading(strings.backgroundDefault),
            PhotoGrid(
              columns: columns,
              tiles: <Widget>[
                PhotoTile(
                  name: strings.backgroundSky,
                  chosen: widget.current.isEmpty,
                  onTap: () => Navigator.of(context).pop(CharConstants.empty),
                ),
              ],
            ),

            for (final BackgroundCategoryEnum c
                in BackgroundCategoryEnum.values)
              if (widget.options.any(
                (BackgroundOptionReadModel o) => o.category == c,
              )) ...<Widget>[
                SheetHeading(backgroundCategoryCopy(c)),
                PhotoGrid(
                  columns: columns,
                  tiles: <Widget>[
                    for (final BackgroundOptionReadModel o in widget.options)
                      if (o.category == c)
                        PhotoTile(
                          name: widget.english ? o.nameEn : o.nameTr,
                          preview: _previews[o.id],
                          chosen: o.id == widget.current,
                          onTap: () => Navigator.of(context).pop(o.id),
                        ),
                  ],
                ),
              ],
            if (widget.options.isEmpty)
              SheetHeading(strings.backgroundsLoading),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.panel)),
          ],
        ),
      ),
    );
  }
}
