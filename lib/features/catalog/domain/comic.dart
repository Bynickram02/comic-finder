enum ComicStatus { finished, releasing, notYetReleased, cancelled, hiatus }

/// Objeto de valor: puntuación de 0 a 100 (como la da la API).
class Score {
  final int value;

  const Score(this.value);

  String get outOfTen => (value / 10).toStringAsFixed(1);
}

/// Entidad: un cómic. Dos cómics son el mismo si tienen el mismo [id].
class Comic {
  final int id;
  final String title;
  final String? coverUrl;
  final Score? score;
  final List<String> genres;
  final String description;
  final int? chapters;
  final ComicStatus? status;
  final int? year;

  final List<int> similarIds;

  const Comic({
    required this.id,
    required this.title,
    this.coverUrl,
    this.score,
    this.genres = const [],
    this.description = '',
    this.chapters,
    this.status,
    this.year,
    this.similarIds = const [],
  });

  @override
  bool operator ==(Object other) => other is Comic && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
