import 'package:flutter/foundation.dart';

import '../application/catalog_use_cases.dart';
import '../domain/catalog.dart';
import '../domain/catalog_repository.dart';

class CatalogController extends ChangeNotifier {
  final LoadSavedCatalog _loadSaved;
  final DownloadCatalog _download;

  CatalogController({
    required this._loadSaved,
    required this._download,
  });

  Catalog? _catalog;
  bool _syncing = false;

  Catalog? get catalog => _catalog;
  bool get hasData => _catalog != null && !_catalog!.isEmpty;

  Future<void> load() async {
    _catalog = await _loadSaved();
    notifyListeners();
  }

  /// Descarga el catálogo. Si falla, se conservan los datos anteriores.
  Future<void> sync({required void Function(SyncProgress) onProgress}) async {
    if (_syncing) {
      throw const CatalogSyncException('Ya hay una descarga en curso');
    }
    _syncing = true;
    try {
      _catalog = await _download(onProgress: onProgress);
      notifyListeners();
    } finally {
      _syncing = false;
    }
  }
}
