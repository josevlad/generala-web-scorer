class Player {
  final String name;
  final Map<String, int?> scores;

  Player({required this.name}) : scores = {
    'ones': null,
    'twos': null,
    'threes': null,
    'fours': null,
    'fives': null,
    'sixes': null,
    'straight': null,
    'full': null,
    'poker': null,
    'generala': null,
    'double_generala': null,
  };

  int get totalScore => scores.values
      .where((v) => v != null)
      .fold(0, (sum, v) => sum + v!);

  bool get hasGenerala =>
      scores['generala'] != null && scores['generala']! > 0;

  bool get hasDoubleGenerala =>
      scores['double_generala'] != null && scores['double_generala']! > 0;

  bool get hasCompletedAllCategories =>
      scores.values.every((v) => v != null);
}