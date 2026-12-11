import 'catalog.dart';

/// Avance de una descarga: de 0.0 a 1.0 y un texto para mostrar.
class SyncProgress {
  final double fraction;
  final String message;

  const SyncProgress(this.fraction, this.message);
}

class CatalogSyncException implements Exception {
  final String message;

  const CatalogSyncException(this.message);

  @override
  String toString() => message;
}

abstract class CatalogRepository {
  /// El catálogo guardado en el teléfono, o null si aún no se ha descargado.
  Future<Catalog?> getSaved();

  /// Descarga el catálogo completo y lo guarda. Lanza [CatalogSyncException] si falla.
  Future<Catalog> download({required void Function(SyncProgress) onProgress});
}
