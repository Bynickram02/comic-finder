import 'features/auth/application/auth_use_cases.dart';
import 'features/auth/infrastructure/auth_local_data_source.dart';
import 'features/auth/infrastructure/auth_repository_impl.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/catalog/application/catalog_use_cases.dart';
import 'features/catalog/infrastructure/anilist_remote_data_source.dart';
import 'features/catalog/infrastructure/catalog_local_data_source.dart';
import 'features/catalog/infrastructure/catalog_repository_impl.dart';
import 'features/catalog/presentation/catalog_controller.dart';
import 'features/favorites/application/favorites_use_cases.dart';
import 'features/favorites/infrastructure/favorites_local_data_source.dart';
import 'features/favorites/infrastructure/favorites_repository_impl.dart';
import 'features/favorites/presentation/favorites_controller.dart';

class AppDependencies {
  final AuthController auth;
  final CatalogController catalog;
  final FavoritesController favorites;

  const AppDependencies({
    required this.auth,
    required this.catalog,
    required this.favorites,
  });
}

Future<AppDependencies> buildDependencies() async {
  final authRepository = AuthRepositoryImpl(AuthLocalDataSource());
  final auth = AuthController(
    restoreSession: RestoreSession(authRepository),
    registerUser: RegisterUser(authRepository),
    loginUser: LoginUser(authRepository),
    logoutUser: LogoutUser(authRepository),
  );

  final catalogRepository = CatalogRepositoryImpl(
    remote: AniListRemoteDataSource(),
    local: CatalogLocalDataSource(),
  );
  final catalog = CatalogController(
    loadSaved: LoadSavedCatalog(catalogRepository),
    download: DownloadCatalog(catalogRepository),
  );

  final favoritesRepository = FavoritesRepositoryImpl(FavoritesLocalDataSource());
  final favorites = FavoritesController(
    loadFavorites: LoadFavorites(favoritesRepository),
    toggleFavorite: ToggleFavorite(favoritesRepository),
  );

  await catalog.load();
  await auth.restore();
  await favorites.loadFor(auth.user?.email);

  auth.addListener(() => favorites.loadFor(auth.user?.email));

  return AppDependencies(auth: auth, catalog: catalog, favorites: favorites);
}
