import '../../catalog/domain/comic.dart';

class Favorites {
  Favorites(Iterable<Comic> comics) : _comics = List.unmodifiable(comics);

  const Favorites._(this._comics);

  static const empty = Favorites._([]);

  final List<Comic> _comics;

  List<Comic> get items => _comics.reversed.toList();

  List<Comic> get oldestFirst => _comics;

  bool contains(int id) => _comics.any((c) => c.id == id);

  Favorites toggled(Comic comic) {
    if (contains(comic.id)) {
      return Favorites(_comics.where((c) => c.id != comic.id));
    }
    return Favorites([..._comics, comic]);
  }
}
