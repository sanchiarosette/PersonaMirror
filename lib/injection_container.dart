import 'package:get_it/get_it.dart';

import 'features/auth/domain/usecases/auth_usecases.dart';
import 'features/auth/data/auth_repository.dart';

/// Dependency Injection container for the application
/// Uses get_it for service locator pattern
final GetIt sl = GetIt.instance;

/// Initialize all dependencies
Future<void> initDependencies() async {
  // Register repositories
  sl.registerLazySingleton<AuthRepository>(
    () => FirebaseAuthRepository(),
  );

  // Register use cases
  sl.registerFactory(() => LoginUseCase(sl()));
  sl.registerFactory(() => RegisterUseCase(sl()));
  sl.registerFactory(() => LogoutUseCase(sl()));
  sl.registerFactory(() => GetCurrentUserUseCase(sl()));
  sl.registerFactory(() => IsAuthenticatedUseCase(sl()));
}
