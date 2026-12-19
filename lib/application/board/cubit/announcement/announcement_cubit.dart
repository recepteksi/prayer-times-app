import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/announcement/use_cases/link_phones_use_case.dart';
import 'package:prayer_times_tv/application/announcement/use_cases/save_announcement_use_case.dart';
import 'package:prayer_times_tv/application/announcement/use_cases/sync_announcement_use_case.dart';
import 'package:prayer_times_tv/application/settings/use_cases/read_settings_use_case.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';

part 'announcement_state.dart';

/// The TV's announcement editor. [save] keeps the text (an empty one takes
/// the announcement away) and, on a phone-linked TV, sends it to the site at
/// once; [remove] is saving nothing. [linkPhones] turns phone editing on (a
/// new code, also to shut out phones that had the old one) or off. The board
/// redraws itself when the editor closes.
@injectable
class AnnouncementCubit extends Cubit<AnnouncementState> {
  AnnouncementCubit(this._read, this._save, this._link, this._sync)
    : super(_stateOf(_read(), _link));

  final ReadSettingsUseCase _read;
  final SaveAnnouncementUseCase _save;
  final LinkPhonesUseCase _link;
  final SyncAnnouncementUseCase _sync;

  static AnnouncementEditState _stateOf(
    BoardSettingsReadModel s,
    LinkPhonesUseCase link,
  ) => AnnouncementEditState(
    text: s.announcement,
    code: s.announceCode,
    link: s.announceCode.isEmpty
        ? CharConstants.empty
        : link.pageUrl(s.announceCode),
    pending: s.announcePending,
  );

  void _show() {
    if (!isClosed) emit(_stateOf(_read(), _link));
  }

  Future<void> save(String text) async {
    _save(text);
    _show();
    await _sync(force: true);
    _show();
  }

  Future<void> remove() => save(CharConstants.empty);

  Future<void> linkPhones({required bool on}) async {
    _link(on: on);
    _show();
    await _sync(force: true);
    _show();
  }
}
