import '../../auth/domain/email.dart';
import '../../catalog/domain/comic.dart';
import '../domain/favorites.dart';
import '../domain/favorites_repository.dart';
import 'favorites_local_data_source.dart';

/// Guarda de cada favorito solo lo básico (id, título, portada y puntuación).
/// El detalle completo se toma del catálogo descargado.
class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesLocalDataSource _local;

  const FavoritesRepositoryImpl(this._local);

  @override
  Future<Favorites> load(Email owner) async {
    final rows = await _local.read(owner);
    return Favorites(rows.map((row) {
      final score = row['score'] as int?;
      return Comic(
        id: row['id'] as int,
        title: row['title'] as String,
        coverUrl: row['cover'] as String?,
        score: score == null ? null : Score(score),
      );
    }));
  }

  @override
  Future<void> save(Email owner, Favorites favorites) {
    return _local.write(owner, [
      for (final c in favorites.oldestFirst)
        {
          'id': c.id,
          'title': c.title,
          'cover': c.coverUrl,
          'score': c.score?.value,
        },
    ]);
  }
}
