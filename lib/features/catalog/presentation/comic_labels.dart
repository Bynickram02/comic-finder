import '../domain/comic.dart';

extension ComicLabels on Comic {
  List<String> get genresEs => genres.map((g) => _genresEs[g] ?? g).toList();

  String? get statusEs => status == null ? null : _statusEs[status];
}

const _statusEs = {
  ComicStatus.finished: 'Finalizado',
  ComicStatus.releasing: 'En publicación',
  ComicStatus.notYetReleased: 'Próximamente',
  ComicStatus.cancelled: 'Cancelado',
  ComicStatus.hiatus: 'En pausa',
};

const _genresEs = {
  'Action': 'Acción',
  'Adventure': 'Aventura',
  'Comedy': 'Comedia',
  'Drama': 'Drama',
  'Ecchi': 'Ecchi',
  'Fantasy': 'Fantasía',
  'Horror': 'Terror',
  'Mahou Shoujo': 'Mahou Shoujo',
  'Mecha': 'Mecha',
  'Music': 'Música',
  'Mystery': 'Misterio',
  'Psychological': 'Psicológico',
  'Romance': 'Romance',
  'Sci-Fi': 'Ciencia ficción',
  'Slice of Life': 'Vida cotidiana',
  'Sports': 'Deportes',
  'Supernatural': 'Sobrenatural',
  'Thriller': 'Suspenso',
};
