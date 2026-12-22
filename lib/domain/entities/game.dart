import 'player.dart';

enum GameStatus { playing, finished }

class Game {
  final List<Player> players;
  final bool doubleGeneralaEnabled;
  int currentPlayerIndex;
  int currentRound;
  GameStatus status;

  /// Jugador que ganó automáticamente con una generala servida, si lo hubo.
  Player? servedGeneralaWinner;

  Game({
    required this.players,
    this.doubleGeneralaEnabled = false,
  })  : currentPlayerIndex = 0,
        currentRound = 1,
        status = GameStatus.playing;

  /// Solo para partidas en curso: el resultado final no se guarda.
  factory Game.fromJson(Map<String, dynamic> json) {
    final game = Game(
      players: (json['players'] as List)
          .map((p) => Player.fromJson(p as Map<String, dynamic>))
          .toList(),
      doubleGeneralaEnabled: json['doubleGenerala'] as bool,
    );
    game.currentPlayerIndex = json['currentPlayer'] as int;
    game.currentRound = json['round'] as int;
    // Falla aquí, y no a mitad de la partida, si los datos no son válidos.
    RangeError.checkValidIndex(game.currentPlayerIndex, game.players);
    return game;
  }

  Map<String, dynamic> toJson() => {
        'players': players.map((p) => p.toJson()).toList(),
        'doubleGenerala': doubleGeneralaEnabled,
        'currentPlayer': currentPlayerIndex,
        'round': currentRound,
      };

  Player get currentPlayer => players[currentPlayerIndex];

  int get totalRounds => doubleGeneralaEnabled ? 11 : 10;

  bool get isLastRound => currentRound == totalRounds;

  bool isCurrentPlayer(Player player) =>
      players.indexOf(player) == currentPlayerIndex;

  void nextTurn() {
    currentPlayerIndex = (currentPlayerIndex + 1) % players.length;
    if (currentPlayerIndex == 0) {
      currentRound++;
    }

    if (currentRound > totalRounds) {
      status = GameStatus.finished;
    }
  }

  void finishByServedGenerala() {
    servedGeneralaWinner = currentPlayer;
    status = GameStatus.finished;
  }

  List<Player> get ranking {
    final sorted = [...players];
    sorted.sort((a, b) => b.totalScore.compareTo(a.totalScore));

    // La generala servida gana la partida sin importar el puntaje.
    final servedWinner = servedGeneralaWinner;
    if (servedWinner != null) {
      sorted.remove(servedWinner);
      sorted.insert(0, servedWinner);
    }
    return sorted;
  }

  Player get winner => ranking.first;

  /// Más de uno si hay empate en el primer lugar.
  List<Player> get winners =>
      players.where((p) => positionOf(p) == 1).toList();

  /// Puesto en la clasificación (1 = primero). Los empatados lo comparten.
  int positionOf(Player player) {
    final servedWinner = servedGeneralaWinner;
    if (player == servedWinner) return 1;

    final ahead = players
        .where((p) => p != servedWinner && p.totalScore > player.totalScore)
        .length;
    return ahead + (servedWinner == null ? 1 : 2);
  }

  bool get hasScores => players.any((p) => p.hasScores);
}