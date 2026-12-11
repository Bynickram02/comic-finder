import 'package:flutter_test/flutter_test.dart';

import 'package:mi_primera_app/features/catalog/domain/comic.dart';
import 'package:mi_primera_app/features/catalog/infrastructure/comic_mapper.dart';

void main() {
  test('fromAniList convierte el JSON de la API', () {
    final comic = ComicMapper.fromAniList({
      'id': 30002,
      'title': {'romaji': 'Berserk', 'english': null},
      'coverImage': {'large': 'https://ejemplo.com/portada.jpg'},
      'averageScore': 92,
      'genres': ['Action', 'Horror'],
      'description': 'Una historia<br>oscura &amp; épica',
      'chapters': 377,
      'status': 'RELEASING',
      'startDate': {'year': 1989},
      'recommendations': {
        'nodes': [
          {
            'mediaRecommendation': {'id': 2},
          },
          null,
        ],
      },
    });

    expect(comic.title, 'Berserk');
    expect(comic.score?.outOfTen, '9.2');
    expect(comic.status, ComicStatus.releasing);
    expect(comic.description, 'Una historia\noscura & épica');
    expect(comic.year, 1989);
    expect(comic.similarIds, [2]);
  });

  test('fromAniList tolera campos vacíos', () {
    final comic = ComicMapper.fromAniList({
      'id': 1,
      'title': {'romaji': 'Sin datos'},
    });

    expect(comic.coverUrl, isNull);
    expect(comic.score, isNull);
    expect(comic.status, isNull);
    expect(comic.similarIds, isEmpty);
  });

  test('lo guardado en el teléfono se lee igual (modo sin internet)', () {
    const original = Comic(
      id: 7,
      title: 'Vagabond',
      coverUrl: 'https://ejemplo.com/v.jpg',
      score: Score(91),
      genres: ['Action', 'Drama'],
      description: 'Un espadachín',
      chapters: 327,
      status: ComicStatus.finished,
      year: 1998,
      similarIds: [1, 2, 3],
    );

    final copy = ComicMapper.fromStored(ComicMapper.toStored(original));

    expect(copy.id, 7);
    expect(copy.title, 'Vagabond');
    expect(copy.score?.value, 91);
    expect(copy.genres, ['Action', 'Drama']);
    expect(copy.description, 'Un espadachín');
    expect(copy.status, ComicStatus.finished);
    expect(copy.year, 1998);
    expect(copy.similarIds, [1, 2, 3]);
  });
}
