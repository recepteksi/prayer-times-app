import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/background/interfaces/background_repository_interface.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';

/// The background photos the site offers (the last list kept, offline);
/// [find] picks one by id (null for none, or one no longer offered).
@injectable
final class ListBackgroundsUseCase {
  const ListBackgroundsUseCase(this._backgrounds);

  final BackgroundRepositoryInterface _backgrounds;

  Future<List<BackgroundOptionReadModel>> call() => _backgrounds.catalog();

  Future<BackgroundOptionReadModel?> find(String id) async => (await call())
      .where((BackgroundOptionReadModel o) => o.id == id)
      .firstOrNull;
}
