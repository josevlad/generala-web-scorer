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

  factory Player.fromJson(Map<String, dynamic> json) {
    final player = Player(name: json['name'] as String);
    final saved = json['scores'] as Map<String, dynamic>;
    for (final category in player.scores.keys.toList()) {
      player.scores[category] = saved[category] as int?;
    }
    return player;
  }

  Map<String, dynamic> toJson() => {'name': name, 'scores': scores};

  int get totalScore => scores.values
      .where((v) => v != null)
      .fold(0, (sum, v) => sum + v!);

  bool get hasScores => scores.values.any((v) => v != null);

  bool get hasGenerala =>
      scores['generala'] != null && scores['generala']! > 0;

  bool get hasDoubleGenerala =>
      scores['double_generala'] != null && scores['double_generala']! > 0;

  void scoreServedGenerala({required bool doubleGeneralaEnabled}) {
    if (doubleGeneralaEnabled && hasGenerala) {
      scores['double_generala'] = 100;
    } else {
      scores['generala'] = 60;
    }
  }

  bool get hasCompletedAllCategories =>
      scores.values.every((v) => v != null);
}