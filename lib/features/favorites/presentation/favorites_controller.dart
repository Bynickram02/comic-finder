import 'package:flutter/foundation.dart';

import '../../auth/domain/email.dart';
import '../../catalog/domain/comic.dart';
import '../application/favorites_use_cases.dart';
import '../domain/favorites.dart';

class FavoritesController extends ChangeNotifier {
  final LoadFavorites _loadFavorites;
  final ToggleFavorite _toggleFavorite;

  FavoritesController({
    required this._loadFavorites,
    required this._toggleFavorite,
  });

  Favorites _favorites = Favorites.empty;
  Email? _owner;

  List<Comic> get items => _favorites.items;

  bool isFavorite(int id) => _favorites.contains(id);

  /// Carga los favoritos de [owner]. Con `null` (sin sesión) los vacía.
  Future<void> loadFor(Email? owner) async {
    _owner = owner;
    if (owner == null) {
      _favorites = Favorites.empty;
      notifyListeners();
      return;
    }

    final loaded = await _loadFavorites(owner);
    if (_owner != owner) return; // mientras cargaba, cambió el usuario
    _favorites = loaded;
    notifyListeners();
  }

  Future<void> toggle(Comic comic) async {
    final owner = _owner;
    if (owner == null) return;

    final updated = await _toggleFavorite(owner, _favorites, comic);
    if (_owner != owner) return;
    _favorites = updated;
    notifyListeners();
  }
}
