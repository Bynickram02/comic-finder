import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/cover_cache.dart';
import '../../../favorites/presentation/favorite_button.dart';
import '../../domain/comic.dart';
import '../catalog_controller.dart';
import '../pages/detail_page.dart';

void openDetail(BuildContext context, Comic comic) {
  final full = context.read<CatalogController>().catalog?.byId(comic.id) ?? comic;
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => DetailPage(comic: full)),
  );
}

class CoverImage extends StatelessWidget {
  final String? url;

  const CoverImage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    if (url == null) {
      return ColoredBox(color: color, child: const Icon(Icons.menu_book, size: 40));
    }
    // Lee la portada del teléfono; solo usa internet si no la tiene guardada.
    return CachedNetworkImage(
      imageUrl: url!,
      cacheManager: coverCache,
      fit: BoxFit.cover,
      placeholder: (_, _) => ColoredBox(color: color),
      errorWidget: (_, _, _) =>
          ColoredBox(color: color, child: const Icon(Icons.broken_image)),
    );
  }
}

class ComicCard extends StatelessWidget {
  final Comic comic;

  const ComicCard({super.key, required this.comic});

  @override
  Widget build(BuildContext context) {
    final score = comic.score?.outOfTen;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => openDetail(context, comic),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CoverImage(url: comic.coverUrl),
                  if (score != null)
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 2),
                            Text(
                              score,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Positioned(right: 2, top: 2, child: FavoriteButton(comic: comic)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            comic.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}
