import 'dart:convert';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_repository.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/background/enums/background_category_enum.dart';
import 'package:prayer_times_tv/domain/background/interfaces/background_repository_interface.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_images_read_model.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/platform/file_store_interface.dart';
import 'package:prayer_times_tv/infrastructure/platform/photo_files_interface.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_http.dart';

/// The site's background catalog ([catalogUrl], `site/backgrounds/
/// backgrounds.json`: `{"images": [{id, category, name: {tr, en}, credit,
/// preview, landscape, portrait}]}`, file names relative to the catalog).
/// Photos are added there any time, with no app update.
///
/// The catalog's text is kept in the small file store ([_catalogFile]) for
/// offline use. Previews are kept as `<id>-s.jpg`, the photo in use as
/// `<id>-l.jpg` and `<id>-p.jpg` ([PhotoFilesInterface]).
@LazySingleton(as: BackgroundRepositoryInterface)
class BackgroundRepository extends BaseRepository
    implements BackgroundRepositoryInterface {
  BackgroundRepository(AppStorage storage)
    : _files = storage.files,
      _photos = storage.photos;

  static const String catalogUrl = String.fromEnvironment(
    'BACKGROUNDS_URL',
    defaultValue:
        'https://prayer-times-tv.vercel.app/backgrounds/backgrounds.json',
  );

  static const String _catalogFile = 'backgrounds.json';
  static const String _userAgent = 'PrayerTimes';
  static const Duration _timeout = Duration(seconds: 15);
  static const String _preview = '-s.jpg';
  static const String _landscape = '-l.jpg';
  static const String _portrait = '-p.jpg';

  final FileStoreInterface? _files;
  final PhotoFilesInterface? _photos;

  @override
  Future<List<BackgroundOptionReadModel>> catalog() async {
    final String? text = await guardOr<String?>(
      () => PlatformHttp.getText(
        catalogUrl,
        userAgent: _userAgent,
        timeout: _timeout,
      ),
      null,
    );
    if (text != null) {
      final List<BackgroundOptionReadModel> fresh = guardSyncOr(
        () => _parse(text),
        const <BackgroundOptionReadModel>[],
      );
      if (fresh.isNotEmpty) {
        guardSyncOr<void>(() => _files?.write(_catalogFile, text), null);
        return fresh;
      }
    }
    return guardSyncOr(
      () => switch (_files?.read(_catalogFile)) {
        final String kept => _parse(kept),
        null => const <BackgroundOptionReadModel>[],
      },
      const <BackgroundOptionReadModel>[],
    );
  }

  static List<BackgroundOptionReadModel> _parse(String text) {
    final Uri base = Uri.parse(catalogUrl);
    final Map<Object?, Object?> json =
        jsonDecode(text) as Map<Object?, Object?>;
    String at(Object? file) => base.resolve(file! as String).toString();
    return <BackgroundOptionReadModel>[
      for (final Object? item in json['images']! as List<Object?>)
        if (item case final Map<Object?, Object?> m)
          BackgroundOptionReadModel(
            id: m['id']! as String,
            category:
                BackgroundCategoryEnum.values.asNameMap()[m['category']] ??
                BackgroundCategoryEnum.other,
            nameTr: (m['name']! as Map<Object?, Object?>)['tr']! as String,
            nameEn: (m['name']! as Map<Object?, Object?>)['en']! as String,
            credit: m['credit'] as String? ?? CharConstants.empty,
            previewUrl: at(m['preview']),
            landscapeUrl: at(m['landscape']),
            portraitUrl: at(m['portrait']),
          ),
    ];
  }

  @override
  Future<Uint8List?> preview(BackgroundOptionReadModel option) async {
    final PhotoFilesInterface? photos = _photos;
    if (photos == null) return null;
    final String name = '${option.id}$_preview';
    return photos.read(name) ??
        await guardOr<Uint8List?>(() async {
          await photos.download(option.previewUrl, name);
          return photos.read(name);
        }, null);
  }

  @override
  Future<bool> save(BackgroundOptionReadModel option) async {
    final PhotoFilesInterface? photos = _photos;
    if (photos == null) return false;
    final String landscape = '${option.id}$_landscape';
    final String portrait = '${option.id}$_portrait';
    final bool done = await guardOr(() async {
      await photos.download(option.landscapeUrl, landscape);
      await photos.download(option.portraitUrl, portrait);
      return true;
    }, false);
    if (!done) {
      photos
        ..delete(landscape)
        ..delete(portrait);
      return false;
    }
    for (final String n in photos.names().toList()) {
      if (n != landscape && n != portrait && !n.endsWith(_preview)) {
        photos.delete(n);
      }
    }
    return true;
  }

  @override
  BackgroundImagesReadModel? saved(String id) {
    final Uint8List? landscape = _photos?.read('$id$_landscape');
    final Uint8List? portrait = _photos?.read('$id$_portrait');
    return landscape == null || portrait == null
        ? null
        : BackgroundImagesReadModel(
            id: id,
            landscape: landscape,
            portrait: portrait,
          );
  }

  @override
  void clear({String keep = CharConstants.empty}) => guardSyncOr<void>(() {
    final PhotoFilesInterface? photos = _photos;
    if (photos == null) return;
    if (keep.isEmpty) {
      photos.clear();
      return;
    }
    final Set<String> kept = <String>{
      '$keep$_preview',
      '$keep$_landscape',
      '$keep$_portrait',
    };
    for (final String n in photos.names().toList()) {
      if (!kept.contains(n)) photos.delete(n);
    }
  }, null);
}
