import 'package:flutter/material.dart';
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

    notifyListeners();
  }

  void recordServedGenerala() {
    if (_game == null) return;

    final player = _game!.currentPlayer;
    final isDoubleMode = _game!.doubleGeneralaEnabled;

    if (isDoubleMode) {
      if (player.hasGenerala && !player.hasDoubleGenerala) {
        player.scores['double_generala'] = 100;
        _game!.finishByServedGenerala();
      } else if (!player.hasGenerala) {
        player.scores['generala'] = 60;
        _game!.nextTurn();
      }
    } else {
      player.scores['generala'] = 60;
      _game!.finishByServedGenerala();
    }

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