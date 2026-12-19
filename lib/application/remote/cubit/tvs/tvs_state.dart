part of 'tvs_cubit.dart';

/// What the phone's TV list shows. It has one thing to show,
/// [TvsShownState].
sealed class TvsState extends Equatable {
  const TvsState();
}

/// The [tvs] this phone manages, how the last attempt to add one went
/// ([result], with the [code] the TV will show), and whether one is being
/// added or the list refreshed ([busy]).
final class TvsShownState extends TvsState {
  const TvsShownState({
    this.tvs = const <LinkedTvReadModel>[],
    this.result,
    this.code = CharConstants.empty,
    this.busy = false,
  });

  final List<LinkedTvReadModel> tvs;
  final LinkResultEnum? result;
  final String code;
  final bool busy;

  @override
  List<Object?> get props => <Object?>[tvs, result, code, busy];
}
