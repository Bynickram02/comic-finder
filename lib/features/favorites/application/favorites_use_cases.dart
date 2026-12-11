import '../../auth/domain/email.dart';
import '../../catalog/domain/comic.dart';
import '../domain/favorites.dart';
import '../domain/favorites_repository.dart';

class LoadFavorites {
  final FavoritesRepository _repository;

  const LoadFavorites(this._repository);

  Future<Favorites> call(Email owner) => _repository.load(owner);
}

class ToggleFavorite {
  final FavoritesRepository _repository;

  const ToggleFavorite(this._repository);

  Future<Favorites> call(Email owner, Favorites current, Comic comic) async {
    final updated = current.toggled(comic);
    await _repository.save(owner, updated);
    return updated;
  }
}
