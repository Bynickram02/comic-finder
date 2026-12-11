import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../favorites/presentation/favorite_button.dart';
import '../../domain/comic.dart';
import '../catalog_controller.dart';
import '../comic_labels.dart';
import '../widgets/comic_card.dart';

class DetailPage extends StatefulWidget {
  final Comic comic;

  const DetailPage({super.key, required this.comic});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final comic = widget.comic;
    final textTheme = Theme.of(context).textTheme;
    final catalog = context.read<CatalogController>().catalog;
    final similar = catalog?.similarTo(comic) ?? const <Comic>[];

    final meta = <Widget>[
      if (comic.score != null)
        Chip(
          avatar: const Icon(Icons.star, color: Colors.amber, size: 18),
          label: Text('${comic.score!.outOfTen} / 10'),
        ),
      if (comic.year != null) Chip(label: Text('${comic.year}')),
      if (comic.chapters != null) Chip(label: Text('${comic.chapters} capítulos')),
      if (comic.statusEs != null) Chip(label: Text(comic.statusEs!)),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 300,
            actions: [FavoriteButton(comic: comic), const SizedBox(width: 8)],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CoverImage(url: comic.coverUrl),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                        stops: [0.5, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(comic.title, style: textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 4, children: meta),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final g in comic.genresEs)
                        Chip(
                          label: Text(g),
                          backgroundColor:
                              Theme.of(context).colorScheme.secondaryContainer,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Sinopsis', style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    comic.description.isEmpty
                        ? 'Sin descripción. Usa "Actualizar datos" para descargarla.'
                        : comic.description,
                    maxLines: _expanded ? null : 6,
                    overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                  ),
                  if (comic.description.length > 250)
                    TextButton(
                      onPressed: () => setState(() {
                        _expanded = !_expanded;
                      }),
                      child: Text(_expanded ? 'Ver menos' : 'Ver más'),
                    ),
                  if (similar.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('Si te gustó este, prueba...', style: textTheme.titleMedium),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 240,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: similar.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, i) => SizedBox(
                          width: 130,
                          child: ComicCard(comic: similar[i]),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
