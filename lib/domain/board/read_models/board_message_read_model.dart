import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/enums/board_message_enum.dart';

/// A menu message: its [kind], the number it names ([count]: days saved),
/// and its words from outside the app ([detail]: a version or a place;
/// [reason]: the TV's diagnosis, or for an app-store update the store, as
/// an `AppStoreEnum` name).
final class BoardMessageReadModel extends BaseReadModel {
  const BoardMessageReadModel(
    this.kind, {
    this.count = ValueConstants.zero,
    this.detail = CharConstants.empty,
    this.reason = CharConstants.empty,
  });

  final BoardMessageEnum kind;
  final int count;
  final String detail;
  final String reason;

  @override
  List<Object?> get props => <Object?>[kind, count, detail, reason];
}
