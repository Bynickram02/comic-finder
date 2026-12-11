import '../domain/catalog.dart';
import '../domain/catalog_repository.dart';

class LoadSavedCatalog {
  final CatalogRepository _repository;

  const LoadSavedCatalog(this._repository);

  Future<Catalog?> call() => _repository.getSaved();
}

class DownloadCatalog {
  final CatalogRepository _repository;

  const DownloadCatalog(this._repository);

  Future<Catalog> call({required void Function(SyncProgress) onProgress}) =>
      _repository.download(onProgress: onProgress);
}
