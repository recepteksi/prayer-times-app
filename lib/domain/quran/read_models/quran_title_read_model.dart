import 'package:prayer_times_tv/core/base/base_read_model.dart';

/// What is being read, for a heading: a passage's [name] ("Bakara 1-5"), or,
/// when [whole], the surah the whole-Quran reading is at.
final class QuranTitleReadModel extends BaseReadModel {
  const QuranTitleReadModel({required this.whole, required this.name});

  final bool whole;
  final String name;

  @override
  List<Object?> get props => <Object?>[whole, name];
}
