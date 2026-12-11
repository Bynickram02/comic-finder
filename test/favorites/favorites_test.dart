import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mi_primera_app/features/auth/domain/email.dart';
import 'package:mi_primera_app/features/catalog/domain/comic.dart';
import 'package:mi_primera_app/features/favorites/application/favorites_use_cases.dart';
import 'package:mi_primera_app/features/favorites/domain/favorites.dart';
import 'package:mi_primera_app/features/favorites/infrastructure/favorites_local_data_source.dart';
import 'package:mi_primera_app/features/favorites/infrastructure/favorites_repository_impl.dart';
import 'package:mi_primera_app/features/favorites/presentation/favorites_controller.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const berserk = Comic(id: 1, title: 'Berserk', score: Score(92));
  const vagabond = Comic(id: 2, title: 'Vagabond');

  test('Favorites agrega y quita sin modificar la lista original', () {
    final vacia = Favorites.empty;
    final una = vacia.toggled(berserk);
    final dos = una.toggled(vagabond);

    expect(vacia.items, isEmpty);
    expect(una.contains(1), isTrue);
    expect(dos.items.map((c) => c.id), [2, 1]);
    expect(dos.toggled(berserk).items.map((c) => c.id), [2]);
  });

  test('cada usuario tiene sus propios favoritos', () async {
    final repo = FavoritesRepositoryImpl(FavoritesLocalDataSource());
    final controller = FavoritesController(
      loadFavorites: LoadFavorites(repo),
      toggleFavorite: ToggleFavorite(repo),
    );
    final ana = Email('ana@correo.com');
    final luis = Email('luis@correo.com');

    await controller.loadFor(ana);
    await controller.toggle(berserk);
    expect(controller.isFavorite(1), isTrue);

    await controller.loadFor(luis);
    expect(controller.isFavorite(1), isFalse);

    await controller.loadFor(ana);
    expect(controller.isFavorite(1), isTrue);
    expect(controller.items.single.score?.value, 92);

    await controller.loadFor(null);
    expect(controller.items, isEmpty);
  });
}
