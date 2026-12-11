import '../../../core/cover_cache.dart';
import '../domain/catalog.dart';
import '../domain/catalog_repository.dart';
import '../domain/comic.dart';
import 'anilist_remote_data_source.dart';
import 'catalog_local_data_source.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  static const _pages = 10; // 10 páginas x 50 = 500 cómics

  final AniListRemoteDataSource remote;
  final CatalogLocalDataSource local;

  const CatalogRepositoryImpl({required this.remote, required this.local});

  @override
  Future<Catalog?> getSaved() => local.read();

  @override
  Future<Catalog> download({
    required void Function(SyncProgress) onProgress,
  }) async {
    final List<Comic> comics;
    try {
      comics = await _downloadComics(onProgress);
    } on CatalogSyncException {
      rethrow;
    } catch (_) {
      throw const CatalogSyncException(
        'No se pudo conectar. Revisa tu internet e inténtalo de nuevo.',
      );
    }

    final catalog = Catalog(comics, DateTime.now());
    await local.write(catalog);
    return catalog;
  }

  Future<List<Comic>> _downloadComics(
    void Function(SyncProgress) onProgress,
  ) async {
    final all = <int, Comic>{};
    for (var page = 1; page <= _pages; page++) {
      onProgress(SyncProgress(
        0.5 * (page - 1) / _pages,
        'Descargando cómics ($page de $_pages)...',
      ));
      final result = await remote.fetchPage(page);
      for (final c in result.comics) {
        all[c.id] = c;
      }
      if (!result.hasNext) break;
    }
    final comics = all.values.toList();

    final covers = comics.map((c) => c.coverUrl).whereType<String>().toList();
    var done = 0;
    var failed = 0;
    for (var i = 0; i < covers.length; i += 8) {
      final chunk = covers.skip(i).take(8).toList();
      await Future.wait(chunk.map((url) async {
        try {
          await coverCache.getSingleFile(url);
        } catch (_) {
          failed++;
        }
      }));
      done += chunk.length;
      onProgress(SyncProgress(
        0.5 + 0.5 * done / covers.length,
        'Descargando portadas ($done de ${covers.length})...',
      ));
    }
    if (failed > covers.length * 0.2) {
      throw const CatalogSyncException('Se perdió la conexión durante la descarga');
    }
    return comics;
  }
}
