import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/di/injection.config.dart';

/// The app's one service locator.
final GetIt getIt = GetIt.instance;

/// Registers every repository, service, use case and cubit; waits for the
/// pre-resolved ones (storage, the Quran session).
@InjectableInit()
Future<GetIt> configureDependencies() async => getIt.init();
