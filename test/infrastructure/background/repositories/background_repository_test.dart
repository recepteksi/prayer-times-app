import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/background/enums/background_category_enum.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';
import 'package:prayer_times_tv/infrastructure/background/repositories/background_repository.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/platform/photo_files_interface.dart';

/// Photos in memory; a URL containing "broken" fails like a lost connection.
final class _Photos implements PhotoFilesInterface {
  final Map<String, Uint8List> files = <String, Uint8List>{};
  int downloads = 0;

  @override
  Uint8List? read(String name) => files[name];

  @override
  Future<void> download(String url, String name) async {
    downloads++;
    if (url.contains('broken')) throw StateError('offline');
    files[name] = Uint8List.fromList(url.codeUnits);
  }

  @override
  void delete(String name) => files.remove(name);

  @override
  Iterable<String> names() => files.keys.toList();

  @override
  void clear() => files.clear();
}

BackgroundOptionReadModel _option(String id, {String host = 'site'}) =>
    BackgroundOptionReadModel(
      id: id,
      category: BackgroundCategoryEnum.mosque,
      nameTr: id,
      nameEn: id,
      credit: 'test',
      previewUrl: 'https://$host/$id-s.jpg',
      landscapeUrl: 'https://$host/$id-l.jpg',
      portraitUrl: 'https://$host/$id-p.jpg',
    );

void main() {
  test('a preview is downloaded once, then read from the device', () async {
    final _Photos photos = _Photos();
    final BackgroundRepository repo = BackgroundRepository(
      AppStorage(photos: photos),
    );
    expect(await repo.preview(_option('a')), isNotNull);
    expect(await repo.preview(_option('a')), isNotNull);
    expect(photos.downloads, 1);
  });

  test('saving keeps only the chosen photo, previews stay', () async {
    final _Photos photos = _Photos();
    final BackgroundRepository repo = BackgroundRepository(
      AppStorage(photos: photos),
    );
    await repo.preview(_option('a'));
    expect(await repo.save(_option('a')), isTrue);
    expect(await repo.save(_option('b')), isTrue);
    expect(repo.saved('a'), isNull);
    expect(repo.saved('b'), isNotNull);
    expect(photos.names(), containsAll(<String>['a-s.jpg', 'b-l.jpg']));
  });

  test('a failed download keeps nothing half and the old photo', () async {
    final _Photos photos = _Photos();
    final BackgroundRepository repo = BackgroundRepository(
      AppStorage(photos: photos),
    );
    await repo.save(_option('a'));
    expect(await repo.save(_option('c', host: 'broken')), isFalse);
    expect(repo.saved('c'), isNull);
    expect(repo.saved('a'), isNotNull);
  });

  test('clear deletes every preview and photo', () async {
    final _Photos photos = _Photos();
    final BackgroundRepository repo = BackgroundRepository(
      AppStorage(photos: photos),
    );
    await repo.preview(_option('a'));
    await repo.save(_option('a'));
    repo.clear();
    expect(photos.names(), isEmpty);
  });

  test(
    'clear keeps the photo in use (not one whose id starts the same)',
    () async {
      final _Photos photos = _Photos();
      final BackgroundRepository repo = BackgroundRepository(
        AppStorage(photos: photos),
      );
      await repo.preview(_option('a'));
      await repo.preview(_option('a-day'));
      await repo.preview(_option('b'));
      await repo.save(_option('a'));
      repo.clear(keep: 'a');
      expect(photos.names().toSet(), <String>{'a-s.jpg', 'a-l.jpg', 'a-p.jpg'});
      expect(repo.saved('a'), isNotNull);
    },
  );
}
