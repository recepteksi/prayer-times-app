import 'package:prayer_times_tv/core/base/base_read_model.dart';

/// A verse, hadith or prayer of the day: [arabic] original when there is a
/// reliable one, the [text] in the board's language, and its [reference].
final class DailyPassageReadModel extends BaseReadModel {
  const DailyPassageReadModel({
    required this.text,
    required this.reference,
    this.arabic,
  });

  final String? arabic;
  final String text;
  final String reference;

  @override
  List<Object?> get props => <Object?>[arabic, text, reference];
}
