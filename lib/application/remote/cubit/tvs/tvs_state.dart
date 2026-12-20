part of 'tvs_cubit.dart';

/// What the phone's TV list shows. It has one thing to show,
/// [TvsShownState].
sealed class TvsState extends Equatable {
  const TvsState();
}

/// The [tvs] this phone manages, how the last attempt to add one went
/// ([result], with the [code] the TV will show), and whether one is being
/// added or the list refreshed ([busy]); [canScan] when this phone can read
/// the TV's code with its camera inside the app.
final class TvsShownState extends TvsState {
  const TvsShownState({
    this.tvs = const <LinkedTvReadModel>[],
    this.result,
    this.code = CharConstants.empty,
    this.busy = false,
    this.canScan = false,
  });

  final List<LinkedTvReadModel> tvs;
  final LinkResultEnum? result;
  final String code;
  final bool busy;
  final bool canScan;

  @override
  List<Object?> get props => <Object?>[tvs, result, code, busy, canScan];
}
