import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import '../domain/entities/game.dart';

class SavedGame {
  final Game game;
  final bool isGroup;

  const SavedGame({required this.game, required this.isGroup});
}

/// Guarda la partida en curso en el navegador, para no perderla al recargar.
/// Si el navegador no permite guardar, la app funciona igual, sin guardado.
class GameStorage {
  static const String _key = 'generala_partida_en_curso';
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      _prefs = null;
    }
  }

  static Future<void> save(Game game, {required bool isGroup}) async {
    try {
      await _prefs?.setString(
        _key,
        jsonEncode({'isGroup': isGroup, 'game': game.toJson()}),
      );
    } catch (_) {
      // Sin espacio o sin permiso: se sigue jugando sin guardar.
    }
  }

  static SavedGame? load() {
    try {
      final raw = _prefs?.getString(_key);
      if (raw == null) return null;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      return SavedGame(
        game: Game.fromJson(data['game'] as Map<String, dynamic>),
        isGroup: data['isGroup'] as bool,
      );
    } catch (_) {
      clear();
      return null;
    }
  }

  static Future<void> clear() async {
    try {
      await _prefs?.remove(_key);
    } catch (_) {
      // Nada que borrar.
    }
  }
}
