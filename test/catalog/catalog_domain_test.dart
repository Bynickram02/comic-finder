import 'package:flutter_test/flutter_test.dart';

import 'package:mi_primera_app/features/catalog/domain/catalog.dart';
import 'package:mi_primera_app/features/catalog/domain/comic.dart';

void main() {
  final berserk = Comic(
    id: 1,
    title: 'Berserk',
    score: const Score(92),
    genres: const ['Action', 'Horror'],
    similarIds: const [2, 99],
  );
  const vagabond = Comic(id: 2, title: 'Vagabond', score: Score(91), genres: ['Action']);
  const nana = Comic(id: 3, title: 'Nana', score: Score(85), genres: ['Romance']);
  const sinNota = Comic(id: 4, title: 'Sin nota', genres: ['Action']);

  final catalog = Catalog([nana, berserk, vagabond, sinNota], DateTime(2026, 12, 11));

  test('filtra por género', () {
    final result = catalog.search(genre: 'Action');
    expect(result.map((c) => c.id), [1, 2, 4]);
  });

  test('busca por título sin importar mayúsculas', () {
    expect(catalog.search(query: 'BERS').single.id, 1);
    expect(catalog.search(query: 'zzz'), isEmpty);
  });

  test('ordena por puntuación y deja los que no tienen nota al final', () {
    final result = catalog.search(sort: ComicSort.score);
    expect(result.map((c) => c.id), [1, 2, 3, 4]);
  });

  test('por defecto respeta el orden de popularidad del catálogo', () {
    expect(catalog.search().map((c) => c.id), [3, 1, 2, 4]);
  });

  test('similarTo solo devuelve cómics que existen en el catálogo', () {
    expect(catalog.similarTo(berserk).map((c) => c.id), [2]);
  });

  test('dos cómics con el mismo id son la misma entidad', () {
    expect(const Comic(id: 1, title: 'A'), const Comic(id: 1, title: 'B'));
  });

  test('Score se muestra de 0 a 10', () {
    expect(const Score(92).outOfTen, '9.2');
  });
}
