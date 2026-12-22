class ScoringRules {
  // Números del 1 al 6
  static int calculateNumber(int number, List<int> dice) {
    return dice.where((d) => d == number).length * number;
  }

  // Juegos mayores: servido = primer tiro, armado = segundo o tercer tiro
  static int straightScore({required bool served}) =>
      served ? 25 : 20;

  static int fullScore({required bool served}) =>
      served ? 35 : 30;

  static int pokerScore({required bool served}) =>
      served ? 45 : 40;

  static int generalaScore() => 60;

  static int doubleGeneralaScore() => 100;

  // Validaciones
  static bool isValidStraight(List<int> dice) {
    final sorted = [...dice]..sort();
    return sorted.toString() == '[1, 2, 3, 4, 5]' ||
        sorted.toString() == '[2, 3, 4, 5, 6]';
  }

  static bool isValidFull(List<int> dice) {
    final counts = <int, int>{};
    for (final d in dice) {
      counts[d] = (counts[d] ?? 0) + 1;
    }
    final values = counts.values.toList()..sort();
    return values.toString() == '[2, 3]';
  }

  static bool isValidPoker(List<int> dice) {
    final counts = <int, int>{};
    for (final d in dice) {
      counts[d] = (counts[d] ?? 0) + 1;
    }
    return counts.values.any((v) => v >= 4);
  }

  static bool isValidGenerala(List<int> dice) {
    return dice.every((d) => d == dice.first);
  }
}