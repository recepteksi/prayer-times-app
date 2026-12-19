import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/background/use_cases/choose_background_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/clear_backgrounds_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/download_backgrounds_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/list_backgrounds_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/load_background_preview_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/read_background_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/update_backgrounds_use_case.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_download_read_model.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_images_read_model.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/board/enums/board_message_enum.dart';
import 'package:prayer_times_tv/domain/board/read_models/board_message_read_model.dart';
import 'package:prayer_times_tv/domain/settings/enums/board_language_enum.dart';

/// The background photos. [open]: the picker: the site's photo list
/// ([choices]), each preview ([previews]), then every photo at full size
/// ([download]), all kept on the device; it goes on when the menu closes.
/// [update]: the list again, without the photos the site took away, and the
/// new ones downloaded. [pick]: a photo: its full-size crops are read (or
/// downloaded), then it is behind the board ([photo]); null = the default sky.
/// [find] gives a photo by id (a phone's choice). [clear]: every downloaded
/// preview and photo is deleted except the photo in use.
@injectable
class PhotosPart {
  PhotosPart(
    this._listBackgrounds,
    this._loadPreview,
    this._chooseBackground,
    this._readBackground,
    this._clearBackgrounds,
    this._downloadBackgrounds,
    this._updateBackgrounds,
  );

  final ListBackgroundsUseCase _listBackgrounds;
  final LoadBackgroundPreviewUseCase _loadPreview;
  final ChooseBackgroundUseCase _chooseBackground;
  final ReadBackgroundUseCase _readBackground;
  final ClearBackgroundsUseCase _clearBackgrounds;
  final DownloadBackgroundsUseCase _downloadBackgrounds;
  final UpdateBackgroundsUseCase _updateBackgrounds;
  final ValueNotifier<BackgroundImagesReadModel?> photo =
      ValueNotifier<BackgroundImagesReadModel?>(null);
  final ValueNotifier<List<BackgroundOptionReadModel>> choices =
      ValueNotifier<List<BackgroundOptionReadModel>>(
        const <BackgroundOptionReadModel>[],
      );
  final ValueNotifier<Map<String, Uint8List>> previews =
      ValueNotifier<Map<String, Uint8List>>(const <String, Uint8List>{});
  final ValueNotifier<BackgroundDownloadReadModel?> download =
      ValueNotifier<BackgroundDownloadReadModel?>(null);
  late final HomeCubit _home;
  bool _saving = false;
  int _round = ValueConstants.zero;
  StreamSubscription<void>? _downloads;

  void attach(HomeCubit home) => _home = home;

  Future<void> showKept() async {
    final BackgroundImagesReadModel? kept = await _readBackground();
    if (!_home.isClosed && kept != null) photo.value ??= kept;
  }

  Future<void> open() async {
    _home.showMenu(BoardMenuEnum.background, keepMessage: false);
    await _fetch(_listBackgrounds());
  }

  Future<void> update() async {
    if (_saving) return;
    _round++;
    _home.say(
      const BoardMessageReadModel(BoardMessageEnum.backgroundsUpdating),
    );
    await _stop();
    if (_home.isClosed) return;
    download.value = null;
    await _fetch(_updateBackgrounds());
  }

  Future<void> _fetch(Future<List<BackgroundOptionReadModel>> read) async {
    final int round = ++_round;
    final List<BackgroundOptionReadModel> list = await read;
    if (_home.isClosed || round != _round) return;
    choices.value = list;
    for (final BackgroundOptionReadModel o in list) {
      if (previews.value.containsKey(o.id)) continue;
      final Uint8List? bytes = await _loadPreview(o);
      if (_home.isClosed || round != _round) return;
      if (bytes != null) {
        previews.value = <String, Uint8List>{...previews.value, o.id: bytes};
      }
    }
    await _stop();
    if (_home.isClosed || round != _round || list.isEmpty) return;
    _downloads = _downloadBackgrounds(list)
        .listen((BackgroundDownloadReadModel d) => download.value = d);
  }

  Future<void> _stop() async => _downloads?.cancel();

  Future<BackgroundOptionReadModel?> find(String id) =>
      _listBackgrounds.find(id);

  Future<void> pick(BackgroundOptionReadModel? option) async {
    if (_saving) return;
    if (option == null) {
      await _chooseBackground(null);
      if (_home.isClosed) return;
      photo.value = null;
      _home.emitBoard(settings: _home.settings);
      _home.closeMenu();
      return;
    }
    _saving = true;
    final String name = _home.settings.language == BoardLanguageEnum.tr
        ? option.nameTr
        : option.nameEn;
    _home.say(
      BoardMessageReadModel(
        BoardMessageEnum.backgroundDownloading,
        detail: name,
      ),
    );
    final BackgroundImagesReadModel? images = await _chooseBackground(option);
    _saving = false;
    if (_home.isClosed) return;
    if (images == null) {
      _home.say(
        BoardMessageReadModel(BoardMessageEnum.backgroundFailed, detail: name),
      );
      return;
    }
    photo.value = images;
    _home.emitBoard(settings: _home.settings);
    _home.closeMenu();
  }

  Future<void> clear() async {
    if (_saving) return;
    _round++;
    await _stop();
    if (_home.isClosed) return;
    download.value = null;
    _clearBackgrounds();
    final String kept = _home.settings.background;
    previews.value = <String, Uint8List>{
      for (final MapEntry<String, Uint8List> e in previews.value.entries)
        if (e.key == kept) e.key: e.value,
    };
    _home.say(const BoardMessageReadModel(BoardMessageEnum.backgroundsCleared));
  }

  void dispose() {
    unawaited(_stop());
    photo.dispose();
    choices.dispose();
    previews.dispose();
    download.dispose();
  }
}
