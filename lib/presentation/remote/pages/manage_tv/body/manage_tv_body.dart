import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/application/remote/cubit/manage_tv/manage_tv_cubit.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/announcement/rules/announcement_rules.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/slideshow_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_map_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_spacing.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/layout/app_scaffold.dart';
import 'package:prayer_times_tv/presentation/board/pages/slideshow/slideshow_page.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/announcement_editor.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/manage_choices.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/manage_row.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/manage_section.dart';
import 'package:prayer_times_tv/presentation/remote/pages/manage_tv/widgets/send_status.dart';

/// The manage screen in the page column: the announcement, the slideshow
/// (its editor, given the TV's slides), then the TV's settings in three groups (only while the TV
/// keeps this phone; a TV that removed it shows why instead), and under them,
/// always in sight, where the last change is. The settings shown
/// are what the TV last reported with the phone's unapplied changes on top;
/// a change sends only the keys it alters.
class ManageTvBody extends StatelessWidget {
  const ManageTvBody({required this.state, super.key});

  final ManageTvShownState state;

  @override
  Widget build(BuildContext context) {
    final ManageTvCubit cubit = context.read<ManageTvCubit>();
    final LinkedTvReadModel? tv = state.tv;
    final BoardSettingsReadModel s = SettingsMapRules.fromMap(
      tv?.shown ?? const <String, Object?>{},
      newId: () => CharConstants.empty,
    );
    final ManageChoices c = ManageChoices(context, cubit, s, (
      BoardSettingsReadModel next,
    ) {
      final Map<String, Object?> was = SettingsMapRules.toMap(s);
      final Map<String, Object?> now = SettingsMapRules.toMap(next);
      final Map<String, Object?> patch = <String, Object?>{
        for (final String k in SettingsMapRules.phoneKeys)
          if (jsonEncode(was[k]) != jsonEncode(now[k])) k: now[k],
      };
      if (patch.isNotEmpty) cubit.change(patch);
    });
    return AppScaffold(
      title: tv == null || tv.title.isEmpty ? strings.tvUnnamed : tv.title,
      onRefresh: state.refreshing ? null : cubit.refresh,
      refreshTip: strings.tvRefresh,
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.panel),
              children: <Widget>[
                if (tv != null &&
                    tv.status == LinkedTvStatusEnum.linked) ...<Widget>[
                  ManageSection(
                    title: strings.announcementMenu,
                    rows: <Widget>[
                      AnnouncementEditor(
                        key: ValueKey<String>(s.announcement),
                        text: s.announcement,
                        onSave: (String text) => c.send(
                          s.withAnnouncement(AnnouncementRules.clean(text)),
                        ),
                      ),
                    ],
                  ),
                  ManageSection(
                    title: strings.slideshowTitle,
                    rows: <Widget>[
                      ManageRow(
                        label: strings.slideshowMenu(
                          s.slideshow.on ? strings.on : strings.off,
                        ),
                        onTap: () async {
                          final SlideshowReadModel? next =
                              await SlideshowPage.open(
                                context,
                                remote: s.slideshow,
                                announcement: s.hasAnnouncement,
                              );
                          if (next != null) {
                            c.send(s.copyWith(slideshow: next));
                          }
                        },
                      ),
                    ],
                  ),
                  ManageSection(
                    title: strings.manageGeneral,
                    rows: <Widget>[
                      for (final (String, VoidCallback) r in c.general)
                        ManageRow(label: r.$1, onTap: r.$2),
                    ],
                  ),
                  ManageSection(
                    title: strings.manageLook,
                    rows: <Widget>[
                      for (final (String, VoidCallback) r in c.look)
                        ManageRow(label: r.$1, onTap: r.$2),
                    ],
                  ),
                  ManageSection(
                    title: strings.managePrayer,
                    rows: <Widget>[
                      for (final (String, VoidCallback) r in c.prayer)
                        ManageRow(label: r.$1, onTap: r.$2),
                    ],
                  ),
                  ManageSection(
                    title: strings.manageQuran,
                    rows: <Widget>[
                      for (final (String, VoidCallback) r in c.quran)
                        ManageRow(label: r.$1, onTap: r.$2),
                    ],
                  ),
                ],
              ],
            ),
          ),
          SendStatus(state: state),
        ],
      ),
    );
  }
}
