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
}