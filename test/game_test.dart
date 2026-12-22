import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:generala_scorer/domain/entities/game.dart';
import 'package:generala_scorer/domain/entities/player.dart';
import 'package:generala_scorer/presentation/providers/game_provider.dart';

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

  test('en un empate ganan todos los que comparten el primer puesto', () {
    final game = Game(players: [...players(), Player(name: 'C')]);
    game.players[0].scores['poker'] = 40;
    game.players[1].scores['poker'] = 40;
    expect(game.winners.map((p) => p.name), ['A', 'B']);
    expect(game.players.map(game.positionOf), [1, 1, 3]);
  });

  test('la generala servida no deja empate en el primer puesto', () {
    final game = Game(players: players());
    game.players[1].scores['poker'] = 60;
    game.players[0].scores['generala'] = 60;
    game.finishByServedGenerala();
    expect(game.winners.map((p) => p.name), ['A']);
    expect(game.positionOf(game.players[1]), 2);
  });

  test('con Doble, la primera generala servida gana la partida', () {
    final provider = GameProvider()
      ..createGame(playerNames: ['A', 'B'], doubleGeneralaEnabled: true);
    provider.recordScore(category: 'poker', score: 45);
    provider.recordServedGenerala();
    final game = provider.game!;
    expect(game.status, GameStatus.finished);
    expect(game.winner.name, 'B');
    expect(game.players[1].scores['generala'], 60);
    expect(game.players[1].scores['double_generala'], isNull);
  });

  test('con la Generala ya anotada, la servida suma la Doble y gana', () {
    final provider = GameProvider()
      ..createGame(playerNames: ['A', 'B'], doubleGeneralaEnabled: true);
    provider.recordScore(category: 'generala', score: 60);
    provider.recordScore(category: 'ones', score: 1);
    provider.recordServedGenerala();
    final game = provider.game!;
    expect(game.status, GameStatus.finished);
    expect(game.winner.name, 'A');
    expect(game.winner.totalScore, 160);
  });

  test('una partida guardada se recupera igual', () {
    final game = Game(players: players(), doubleGeneralaEnabled: true);
    game.players[0].scores['poker'] = 45;
    game.nextTurn();
    final json = jsonDecode(jsonEncode(game.toJson())) as Map<String, dynamic>;
    final copy = Game.fromJson(json);
    expect(copy.currentPlayer.name, 'B');
    expect(copy.currentRound, 1);
    expect(copy.doubleGeneralaEnabled, isTrue);
    expect(copy.players[0].scores, game.players[0].scores);
  });
}
