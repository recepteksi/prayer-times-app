import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// Names a TV on this phone only (owner 2026-12-20: to tell TVs apart). The
/// name is trimmed and cut to `RemoteRules.maxName` characters; an empty one
/// takes the name away, so the TV shows its place again.
@injectable
final class RenameTvUseCase {
  const RenameTvUseCase(this._store);

  final RemoteStoreInterface _store;

  void call(String tvId, String name) {
    final String t = name.trim();
    final String kept = t.length > RemoteRules.maxName
        ? t.substring(ValueConstants.zero, RemoteRules.maxName).trim()
        : t;
    _store.saveTvs(<LinkedTvReadModel>[
      for (final LinkedTvReadModel tv in _store.tvs())
        tv.tvId == tvId ? tv.copyWith(name: kept) : tv,
    ]);
  }
}
