import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../domain/catalog.dart';
import 'comic_mapper.dart';

class CatalogLocalDataSource {
  static const _fileName = 'catalogo.json';

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  /// Devuelve null si no hay archivo o está dañado (se volverá a descargar).
  Future<Catalog?> read() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;

      final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final comics = (data['comics'] as List<dynamic>)
          .map((c) => ComicMapper.fromStored(c as Map<String, dynamic>))
          .toList();
      if (comics.isEmpty) return null;

      final updatedAt = DateTime.tryParse(data['updatedAt'] as String? ?? '');
      return Catalog(comics, updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0));
    } catch (_) {
      return null;
    }
  }

  Future<void> write(Catalog catalog) async {
    final file = await _file();
    // Primero a un archivo temporal, para no dañar el anterior si algo falla.
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode({
      'updatedAt': catalog.updatedAt.toIso8601String(),
      'comics': catalog.comics.map(ComicMapper.toStored).toList(),
    }));
    await tmp.rename(file.path);
  }
}
