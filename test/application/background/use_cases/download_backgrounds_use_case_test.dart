import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/application/background/use_cases/download_backgrounds_use_case.dart';
import 'package:prayer_times_tv/domain/background/enums/background_category_enum.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_download_read_model.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';
import 'package:prayer_times_tv/infrastructure/background/repositories/background_repository.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/platform/photo_files_interface.dart';

/// Photos in memory; nothing can be fetched while [offline].
final class _Photos implements PhotoFilesInterface {
  final Set<String> files = <String>{};
  bool offline = false;
  int downloads = 0;

  @override
  Future<Uint8List?> read(String name) async =>
      files.contains(name) ? Uint8List(1) : null;

  @override
  Future<void> download(String url, String name) async {
    downloads++;
    if (offline) throw StateError('offline');
    files.add(name);
  }

  @override
  void delete(String name) => files.remove(name);

  @override
  Iterable<String> names() => files.toList();
}

void main() {
  final List<BackgroundOptionReadModel> options = <BackgroundOptionReadModel>[
    for (final String id in <String>['a', 'b', 'c', 'd'])
      BackgroundOptionReadModel(
        id: id,
        category: BackgroundCategoryEnum.mosque,
        nameTr: id,
        nameEn: id,
        credit: 'test',
        previewUrl: '$id-s.jpg',
        landscapeUrl: '$id-l.jpg',
        portraitUrl: '$id-p.jpg',
      ),
  ];

  test('all photos come; offline it gives up, then goes on later', () async {
    final _Photos photos = _Photos()..offline = true;
    final DownloadBackgroundsUseCase download = DownloadBackgroundsUseCase(
      BackgroundRepository(AppStorage(photos: photos)),
    );
    BackgroundDownloadReadModel last = await download(options).last;
    expect((last.done, last.partly), (0, true));
    expect(photos.downloads, 2);

    photos
      ..offline = false
      ..files.addAll(<String>['a-l.jpg', 'a-p.jpg']);
    last = await download(options).last;
    expect((last.done, last.total, last.partly), (4, 4, false));
    expect(photos.downloads, 2 + 6);

    last = await download(options).last;
    expect(last.partly, isFalse);
    expect(photos.downloads, 2 + 6);
  });
}
