part of 'home_cubit.dart';

/// What the home page shows: the board alone ([HomeBoardState]) or the board
/// under an open menu ([HomeMenuState]). Both carry the [board] of this
/// minute and the [status] around it.
sealed class HomeState extends Equatable {
  const HomeState({required this.board, required this.status});

  final BoardReadModel board;
  final HomeStatus status;

  HomeState withBoard(BoardReadModel board);

  HomeState withStatus(HomeStatus status);
}

/// The board with nothing over it.
final class HomeBoardState extends HomeState {
  const HomeBoardState({required super.board, required super.status});

  @override
  HomeBoardState withBoard(BoardReadModel board) =>
      HomeBoardState(board: board, status: status);

  @override
  HomeBoardState withStatus(HomeStatus status) =>
      HomeBoardState(board: board, status: status);

  @override
  List<Object?> get props => <Object?>[board, status];
}

/// A [menu] open over the board, with the [message] of the last action,
/// the voice whose delete was pressed once ([confirmDeleteId]), and the surah
/// whose first ayah is being chosen ([ayahSurah]).
final class HomeMenuState extends HomeState {
  const HomeMenuState({
    required super.board,
    required super.status,
    required this.menu,
    this.message,
    this.confirmDeleteId,
    this.ayahSurah,
  });

  final BoardMenuEnum menu;
  final BoardMessageReadModel? message;
  final String? confirmDeleteId;
  final int? ayahSurah;

  @override
  HomeMenuState withBoard(BoardReadModel board) => HomeMenuState(
    board: board,
    status: status,
    menu: menu,
    message: message,
    confirmDeleteId: confirmDeleteId,
    ayahSurah: ayahSurah,
  );

  @override
  HomeMenuState withStatus(HomeStatus status) => HomeMenuState(
    board: board,
    status: status,
    menu: menu,
    message: message,
    confirmDeleteId: confirmDeleteId,
    ayahSurah: ayahSurah,
  );

  @override
  List<Object?> get props => <Object?>[
    board,
    status,
    menu,
    message,
    confirmDeleteId,
    ayahSurah,
  ];
}

/// The board's moving parts: a times download running ([syncing]), an update
/// being checked or installed, or waiting for the install permission, a newer
/// version waiting in the app store ([storeVersion], empty = none); the new
/// design's name shown after ◂ ▸ ([designNameShown]); the mouse / touch
/// control bar up ([controlsShown]); [fullScreen] is the browser's.
/// [revision] grows whenever something the state does not hold changed — a
/// voice download moved, the Quran's reader, reading or pause — so the board
/// rebuilds (an equal state is never emitted).
final class HomeStatus extends Equatable {
  const HomeStatus({
    this.syncing = false,
    this.checkingUpdate = false,
    this.updateInstalling = false,
    this.updateNeedsPermission = false,
    this.storeVersion = CharConstants.empty,
    this.designNameShown = false,
    this.controlsShown = false,
    this.revision = ValueConstants.zero,
    this.fullScreen = false,
  });

  final bool syncing;
  final bool checkingUpdate;
  final bool updateInstalling;
  final bool updateNeedsPermission;
  final String storeVersion;
  final bool designNameShown;
  final bool controlsShown;
  final int revision;
  final bool fullScreen;

  HomeStatus copyWith({
    bool? syncing,
    bool? checkingUpdate,
    bool? updateInstalling,
    bool? updateNeedsPermission,
    String? storeVersion,
    bool? designNameShown,
    bool? controlsShown,
    int? revision,
    bool? fullScreen,
  }) => HomeStatus(
    syncing: syncing ?? this.syncing,
    checkingUpdate: checkingUpdate ?? this.checkingUpdate,
    updateInstalling: updateInstalling ?? this.updateInstalling,
    updateNeedsPermission: updateNeedsPermission ?? this.updateNeedsPermission,
    storeVersion: storeVersion ?? this.storeVersion,
    designNameShown: designNameShown ?? this.designNameShown,
    controlsShown: controlsShown ?? this.controlsShown,
    revision: revision ?? this.revision,
    fullScreen: fullScreen ?? this.fullScreen,
  );

  @override
  List<Object?> get props => <Object?>[
    syncing,
    checkingUpdate,
    updateInstalling,
    updateNeedsPermission,
    storeVersion,
    designNameShown,
    controlsShown,
    revision,
    fullScreen,
  ];
}
