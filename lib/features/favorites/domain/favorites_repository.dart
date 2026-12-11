import '../../auth/domain/email.dart';
import 'favorites.dart';

abstract class FavoritesRepository {
  Future<Favorites> load(Email owner);

  Future<void> save(Email owner, Favorites favorites);
}
