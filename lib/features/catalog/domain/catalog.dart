import 'comic.dart';

enum ComicSort { popularity, score }

class Catalog {
  Catalog(List<Comic> comics, this.updatedAt)
      : comics = List.unmodifiable(comics),
        _byId = {for (final c in comics) c.id: c};

  /// Ordenados de más a menos populares.
  final List<Comic> comics;
  final DateTime updatedAt;
  final Map<int, Comic> _byId;

  bool get isEmpty => comics.isEmpty;

  Comic? byId(int id) => _byId[id];

  List<Comic> similarTo(Comic comic) =>
      comic.similarIds.map(byId).whereType<Comic>().toList();

  List<Comic> search({
    String? genre,
    String query = '',
    ComicSort sort = ComicSort.popularity,
  }) {
    final text = query.trim().toLowerCase();
    final result = comics.where((c) {
      final matchesGenre = genre == null || c.genres.contains(genre);
      final matchesText = text.isEmpty || c.title.toLowerCase().contains(text);
      return matchesGenre && matchesText;
    }).toList();

    if (sort == ComicSort.score) {
      result.sort(
        (a, b) => (b.score?.value ?? -1).compareTo(a.score?.value ?? -1),
      );
    }
    return result;
  }
}
