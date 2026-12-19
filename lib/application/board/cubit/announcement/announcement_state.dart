part of 'announcement_cubit.dart';

/// What the announcement editor shows. It has one thing to show,
/// [AnnouncementEditState]: the saved `text`, the phone `code` (empty =
/// phones off) with its page `link`, and `pending`: the TV's text has not
/// reached the site yet.
sealed class AnnouncementState extends Equatable {
  const AnnouncementState();
}

/// The editor with the TV's announcement and phone link (see
/// [AnnouncementState]); [phones]: phones may edit it.
final class AnnouncementEditState extends AnnouncementState {
  const AnnouncementEditState({
    required this.text,
    required this.code,
    required this.link,
    required this.pending,
  });

  final String text;
  final String code;
  final String link;
  final bool pending;

  bool get phones => code.isNotEmpty;

  @override
  List<Object?> get props => <Object?>[text, code, link, pending];
}
