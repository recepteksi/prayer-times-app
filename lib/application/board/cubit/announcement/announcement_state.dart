part of 'announcement_cubit.dart';

/// What the announcement editor shows. It has one thing to show,
/// [AnnouncementEditState]: the saved `text`.
sealed class AnnouncementState extends Equatable {
  const AnnouncementState();
}

/// The editor with the TV's saved announcement [text] (empty: none).
final class AnnouncementEditState extends AnnouncementState {
  const AnnouncementEditState({required this.text});

  final String text;

  @override
  List<Object?> get props => <Object?>[text];
}
