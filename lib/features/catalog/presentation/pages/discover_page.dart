import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/presentation/auth_controller.dart';
import '../../domain/catalog.dart';
import '../../domain/comic.dart';
import '../catalog_controller.dart';
import '../widgets/comic_card.dart';
import 'sync_page.dart';

const _genres = <(String, String?)>[
  ('Todos', null),
  ('Acción', 'Action'),
  ('Aventura', 'Adventure'),
  ('Comedia', 'Comedy'),
  ('Drama', 'Drama'),
  ('Fantasía', 'Fantasy'),
  ('Terror', 'Horror'),
  ('Misterio', 'Mystery'),
  ('Romance', 'Romance'),
  ('Ciencia ficción', 'Sci-Fi'),
  ('Vida cotidiana', 'Slice of Life'),
  ('Sobrenatural', 'Supernatural'),
  ('Psicológico', 'Psychological'),
  ('Deportes', 'Sports'),
];

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final _searchCtrl = TextEditingController();

  String? _genre;
  ComicSort _sort = ComicSort.popularity;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _surprise(List<Comic> comics) {
    if (comics.isEmpty) return;
    openDetail(context, comics[Random().nextInt(comics.length)]);
  }

  String _formatDate(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogController>().catalog;
    if (catalog == null) return const SizedBox.shrink();

    final comics = catalog.search(genre: _genre, query: _query, sort: _sort);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cómic Finder'),
        actions: [_buildAccountMenu()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _surprise(comics),
        icon: const Icon(Icons.casino),
        label: const Text('Sorpréndeme'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Buscar por título...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {
                            _query = '';
                          });
                        },
                      ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(28)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (value) => setState(() {
                _query = value;
              }),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _genres.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final (label, value) = _genres[i];
                return ChoiceChip(
                  label: Text(label),
                  selected: _genre == value,
                  onSelected: (_) => setState(() {
                    _genre = value;
                  }),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: SegmentedButton<ComicSort>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ComicSort.popularity, label: Text('Populares')),
                ButtonSegment(value: ComicSort.score, label: Text('Mejor valorados')),
              ],
              selected: {_sort},
              onSelectionChanged: (selection) => setState(() {
                _sort = selection.first;
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${comics.length} cómics · Datos del ${_formatDate(catalog.updatedAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          Expanded(child: _buildGrid(comics)),
        ],
      ),
    );
  }

  Widget _buildAccountMenu() {
    final auth = context.read<AuthController>();
    final name = auth.name;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: PopupMenuButton<String>(
        tooltip: 'Mi cuenta',
        icon: CircleAvatar(
          radius: 16,
          child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
        ),
        itemBuilder: (context) => [
          PopupMenuItem(enabled: false, child: Text('Hola, $name')),
          const PopupMenuItem(
            value: 'sync',
            child: ListTile(
              leading: Icon(Icons.sync),
              title: Text('Actualizar datos'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const PopupMenuItem(
            value: 'logout',
            child: ListTile(
              leading: Icon(Icons.logout),
              title: Text('Cerrar sesión'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
        onSelected: (value) {
          if (value == 'logout') {
            auth.logout();
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SyncPage(canCancel: true)),
            );
          }
        },
      ),
    );
  }

  Widget _buildGrid(List<Comic> comics) {
    if (comics.isEmpty) {
      return const Center(child: Text('No encontramos cómics con esos filtros'));
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        childAspectRatio: 0.55,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: comics.length,
      itemBuilder: (context, i) => ComicCard(comic: comics[i]),
    );
  }
}
