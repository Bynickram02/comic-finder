import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../catalog/domain/comic.dart';
import 'favorites_controller.dart';

class FavoriteButton extends StatelessWidget {
  final Comic comic;

  const FavoriteButton({super.key, required this.comic});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesController>();
    final isFav = favorites.isFavorite(comic.id);

    return IconButton(
      tooltip: isFav ? 'Quitar de favoritos' : 'Agregar a favoritos',
      style: IconButton.styleFrom(backgroundColor: Colors.black54),
      visualDensity: VisualDensity.compact,
      icon: Icon(
        isFav ? Icons.favorite : Icons.favorite_border,
        color: isFav ? Colors.redAccent : Colors.white,
        size: 20,
      ),
      onPressed: () => favorites.toggle(comic),
    );
  }
}
