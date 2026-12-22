import 'package:flutter/material.dart';
import '../../data/game_storage.dart';
import '../../domain/entities/game.dart';
import '../../domain/entities/player.dart';

class GameProvider extends ChangeNotifier {
  Game? _game;

  Game? get game => _game;
  bool get hasGame => _game != null;

  void createGame({
    required List<String> playerNames,
    bool doubleGeneralaEnabled = false,
  }) {
    final players = playerNames
        .map((name) => Player(name: name))
        .toList();

    _game = Game(
      players: players,
      doubleGeneralaEnabled: doubleGeneralaEnabled,
    );

    notifyListeners();
  }

  void recordScore({
    required String category,
    required int score,
    bool isCorrection = false,
  }) {
    if (_game == null) return;
    _game!.currentPlayer.scores[category] = score;

    if (!isCorrection) {
      _game!.nextTurn();
    }

    _save();
    notifyListeners();
  }

  /// La generala servida siempre gana la partida. Si el jugador ya tenía la
  /// Generala y se juega con Doble, además anota los 100 de la Doble.
  void recordServedGenerala() {
    if (_game == null) return;

    _game!.currentPlayer.scoreServedGenerala(
      doubleGeneralaEnabled: _game!.doubleGeneralaEnabled,
    );
    _game!.finishByServedGenerala();

    _save();
    notifyListeners();
  }

  void _save() {
    final game = _game!;
    if (game.status == GameStatus.finished) {
      GameStorage.clear();
    } else {
      GameStorage.save(game, isGroup: true);
    }
  }

  void restoreGame(Game game) {
    _game = game;
    notifyListeners();
  }

  void resetGame() {
    _game = null;
    notifyListeners();
  }

  void restartGame() {
    if (_game == null) return;
    final reorderedPlayers = _game!.ranking.map((p) => Player(name: p.name)).toList();
    _game = Game(
      players: reorderedPlayers,
      doubleGeneralaEnabled: _game!.doubleGeneralaEnabled,
    );
    notifyListeners();
  }
}