import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/announcement/use_cases/save_announcement_use_case.dart';
import 'package:prayer_times_tv/application/settings/use_cases/read_settings_use_case.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';

part 'announcement_state.dart';

/// The TV's announcement editor. [save] keeps the text (an empty one takes
/// the announcement away); [remove] is saving nothing. The board redraws
/// itself when the editor closes, and paired phones see the text at the TV's
/// next report.
@injectable
class AnnouncementCubit extends Cubit<AnnouncementState> {
  AnnouncementCubit(ReadSettingsUseCase read, this._save)
    : super(AnnouncementEditState(text: read().announcement));

  final SaveAnnouncementUseCase _save;

  void save(String text) {
    final String kept = _save(text).announcement;
    if (!isClosed) emit(AnnouncementEditState(text: kept));
  }

  void remove() => save(CharConstants.empty);
}
