class Player {
  final String name;
  int score;
  int? selectedNumber;

  Player({
    required this.name,
    this.score = 0,
    this.selectedNumber,
  });

  Player copyWith({
    String? name,
    int? score,
    int? selectedNumber,
  }) {
    return Player(
      name: name ?? this.name,
      score: score ?? this.score,
      selectedNumber: selectedNumber ?? this.selectedNumber,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'score': score,
      'selectedNumber': selectedNumber,
    };
  }

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      name: json['name'] ?? '',
      score: json['score'] ?? 0,
      selectedNumber: json['selectedNumber'],
    );
  }
}