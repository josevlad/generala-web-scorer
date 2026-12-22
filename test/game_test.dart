import 'package:flutter_test/flutter_test.dart';
import 'package:generala_scorer/domain/entities/game.dart';
import 'package:generala_scorer/domain/entities/player.dart';

void main() {
  List<Player> players() => [Player(name: 'A'), Player(name: 'B')];

  test('la generala servida gana aunque otro tenga más puntos', () {
    final game = Game(players: players());
    game.players[1].scores['poker'] = 45;
    game.players[1].scores['full'] = 35;
    game.players[0].scores['generala'] = 60;
    game.finishByServedGenerala();

    expect(game.status, GameStatus.finished);
    expect(game.winner.name, 'A');
    expect(game.ranking.map((p) => p.name), ['A', 'B']);
  });

  test('sin generala servida gana el mayor puntaje', () {
    final game = Game(players: players());
    game.players[1].scores['poker'] = 45;
    expect(game.winner.name, 'B');
  });

  test('con generala doble se juegan 11 vueltas', () {
    expect(Game(players: players()).totalRounds, 10);
    final game = Game(players: players(), doubleGeneralaEnabled: true);
    expect(game.totalRounds, 11);
    for (var i = 0; i < 21; i++) {
      game.nextTurn();
    }
    expect(game.status, GameStatus.playing);
    game.nextTurn();
    expect(game.status, GameStatus.finished);
  });
}
