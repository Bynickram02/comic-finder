import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/domain/email.dart';

class FavoritesLocalDataSource {
  String _key(Email owner) => 'favoritos_${owner.value}';

  Future<List<Map<String, dynamic>>> read(Email owner) async {
    final prefs = await SharedPreferences.getInstance();
    final rows = <Map<String, dynamic>>[];
    for (final raw in prefs.getStringList(_key(owner)) ?? const <String>[]) {
      try {
        rows.add(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // Ignoramos entradas dañadas.
      }
    }
    return rows;
  }

  Future<void> write(Email owner, List<Map<String, dynamic>> rows) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key(owner), rows.map(jsonEncode).toList());
  }
}
