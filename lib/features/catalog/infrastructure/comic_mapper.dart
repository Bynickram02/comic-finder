import '../domain/comic.dart';

const _statusFromApi = {
  'FINISHED': ComicStatus.finished,
  'RELEASING': ComicStatus.releasing,
  'NOT_YET_RELEASED': ComicStatus.notYetReleased,
  'CANCELLED': ComicStatus.cancelled,
  'HIATUS': ComicStatus.hiatus,
};

final _statusToApi = {for (final e in _statusFromApi.entries) e.value: e.key};

class ComicMapper {
  const ComicMapper._();

  static Comic fromAniList(Map<String, dynamic> json) {
    final titles = json['title'] as Map<String, dynamic>? ?? const {};
    final cover = json['coverImage'] as Map<String, dynamic>?;
    final recNodes = (json['recommendations']?['nodes'] as List<dynamic>?) ?? const [];
    final score = json['averageScore'] as int?;

    return Comic(
      id: json['id'] as int,
      title: (titles['english'] ?? titles['romaji'] ?? 'Sin título') as String,
      coverUrl: cover?['large'] as String?,
      score: score == null ? null : Score(score),
      genres: (json['genres'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      description: cleanDescription(json['description'] as String?),
      chapters: json['chapters'] as int?,
      status: _statusFromApi[json['status']],
      year: json['startDate']?['year'] as int?,
      similarIds: recNodes
          .map((n) => n?['mediaRecommendation']?['id'])
          .whereType<int>()
          .toList(),
    );
  }

  static Map<String, dynamic> toStored(Comic c) => {
        'id': c.id,
        'title': c.title,
        'cover': c.coverUrl,
        'score': c.score?.value,
        'genres': c.genres,
        'description': c.description,
        'chapters': c.chapters,
        'status': _statusToApi[c.status],
        'year': c.year,
        'similar': c.similarIds,
      };

  static Comic fromStored(Map<String, dynamic> json) {
    final score = json['score'] as int?;
    return Comic(
      id: json['id'] as int,
      title: json['title'] as String,
      coverUrl: json['cover'] as String?,
      score: score == null ? null : Score(score),
      genres: (json['genres'] as List<dynamic>? ?? const []).cast<String>(),
      description: json['description'] as String? ?? '',
      chapters: json['chapters'] as int?,
      status: _statusFromApi[json['status']],
      year: json['year'] as int?,
      similarIds: (json['similar'] as List<dynamic>? ?? const []).cast<int>(),
    );
  }

  static String cleanDescription(String? raw) {
    if (raw == null) return '';
    return raw
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .trim();
  }
}
