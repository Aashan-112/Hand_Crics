import 'achievement.dart';

class User {
  final String id;
  final String username;
  final String email;
  final String? avatarUrl;
  final List<String> unlockedAchievements;
  final PlayerStats playerStats;
  final int achievementPoints;

  User({
    required this.id, 
    required this.username, 
    required this.email, 
    this.avatarUrl,
    this.unlockedAchievements = const [],
    this.playerStats = const PlayerStats(),
    this.achievementPoints = 0,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['_id'] as String,
        username: json['username'] as String,
        email: json['email'] as String,
        avatarUrl: json['avatarUrl'] as String?,
        unlockedAchievements: List<String>.from(json['unlockedAchievements'] ?? []),
        playerStats: json['playerStats'] != null 
            ? PlayerStats.fromJson(json['playerStats']) 
            : const PlayerStats(),
        achievementPoints: json['achievementPoints'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'username': username,
        'email': email,
        'avatarUrl': avatarUrl,
        'unlockedAchievements': unlockedAchievements,
        'playerStats': playerStats.toJson(),
        'achievementPoints': achievementPoints,
      };

  User copyWith({
    String? id,
    String? username,
    String? email,
    String? avatarUrl,
    List<String>? unlockedAchievements,
    PlayerStats? playerStats,
    int? achievementPoints,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
      playerStats: playerStats ?? this.playerStats,
      achievementPoints: achievementPoints ?? this.achievementPoints,
    );
  }
}
