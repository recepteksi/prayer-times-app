import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/domain/background/enums/background_category_enum.dart';

/// One photo of the site's background catalog (`site/backgrounds`).
///
/// [id] names it in the settings; [nameTr] / [nameEn] are shown in the
/// picker; [credit] is the photographer and licence, shown under it. The
/// three addresses are a small [previewUrl] (kept on the device once the
/// picker showed it), and the full-size [landscapeUrl] and [portraitUrl]
/// (kept only for the photo in use).
final class BackgroundOptionReadModel extends BaseReadModel {
  const BackgroundOptionReadModel({
    required this.id,
    required this.category,
    required this.nameTr,
    required this.nameEn,
    required this.credit,
    required this.previewUrl,
    required this.landscapeUrl,
    required this.portraitUrl,
  });

  final String id;
  final BackgroundCategoryEnum category;
  final String nameTr;
  final String nameEn;
  final String credit;
  final String previewUrl;
  final String landscapeUrl;
  final String portraitUrl;

  @override
  List<Object?> get props => <Object?>[
    id,
    category,
    nameTr,
    nameEn,
    credit,
    previewUrl,
    landscapeUrl,
    portraitUrl,
  ];
}
