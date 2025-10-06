class Game {
  final String id;
  final String userId;
  final int score;
  final String mode;
  final String? opponent;
  final DateTime createdAt;

  Game({
    required this.id,
    required this.userId,
    required this.score,
    required this.mode,
    this.opponent,
    required this.createdAt,
  });

  factory Game.fromJson(Map<String, dynamic> json) => Game(
        id: json['_id'] as String,
        userId: (json['user'] is String) ? json['user'] as String : (json['user']['_id'] as String),
        score: json['score'] as int,
        mode: json['mode'] as String,
        opponent: json['opponent'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
