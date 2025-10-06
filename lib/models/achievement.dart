import 'package:flutter/material.dart';

enum AchievementType {
  firstGame,
  firstWin,
  boundary4,
  boundary6,
  streak3,
  streak5,
  streak10,
  wicket,
  milestone10,
  milestone25,
  milestone50,
  milestone100,
  perfectGame,
  quickWin,
  comeback,
}

enum AchievementCategory {
  gameplay,
  scoring,
  streaks,
  milestones,
  special,
}

class Achievement {
  final AchievementType type;
  final String id;
  final String title;
  final String description;
  final String emoji;
  final Color color;
  final AchievementCategory category;
  final int maxProgress;
  final bool isUnlocked;
  final int currentProgress;
  final DateTime? unlockedAt;
  final int points;

  const Achievement({
    required this.type,
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.color,
    required this.category,
    this.maxProgress = 1,
    this.isUnlocked = false,
    this.currentProgress = 0,
    this.unlockedAt,
    this.points = 10,
  });

  Achievement copyWith({
    AchievementType? type,
    String? id,
    String? title,
    String? description,
    String? emoji,
    Color? color,
    AchievementCategory? category,
    int? maxProgress,
    bool? isUnlocked,
    int? currentProgress,
    DateTime? unlockedAt,
    int? points,
  }) {
    return Achievement(
      type: type ?? this.type,
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      emoji: emoji ?? this.emoji,
      color: color ?? this.color,
      category: category ?? this.category,
      maxProgress: maxProgress ?? this.maxProgress,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      currentProgress: currentProgress ?? this.currentProgress,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      points: points ?? this.points,
    );
  }

  double get progressPercentage => maxProgress > 0 ? (currentProgress / maxProgress).clamp(0.0, 1.0) : 0.0;

  bool get isCompleted => currentProgress >= maxProgress;

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'id': id,
      'title': title,
      'description': description,
      'emoji': emoji,
      'color': '0x${color.value.toRadixString(16).padLeft(8, '0')}',
      'category': category.name,
      'maxProgress': maxProgress,
      'isUnlocked': isUnlocked,
      'currentProgress': currentProgress,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'points': points,
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      type: AchievementType.values.firstWhere((e) => e.name == json['type']),
      id: json['id'],
      title: json['title'],
      description: json['description'],
      emoji: json['emoji'],
      color: json['color'] is String 
          ? Color(int.parse(json['color']))
          : Color(json['color']),
      category: AchievementCategory.values.firstWhere((e) => e.name == json['category']),
      maxProgress: json['maxProgress'] ?? 1,
      isUnlocked: json['isUnlocked'] ?? false,
      currentProgress: json['currentProgress'] ?? 0,
      unlockedAt: json['unlockedAt'] != null ? DateTime.parse(json['unlockedAt']) : null,
      points: json['points'] ?? 10,
    );
  }
}

class PlayerStats {
  final int totalGames;
  final int totalWins;
  final int totalScore;
  final int bestStreak;
  final int currentStreak;
  final int boundary4Count;
  final int boundary6Count;
  final int wicketCount;
  final int fouls;
  final DateTime? lastPlayed;

  const PlayerStats({
    this.totalGames = 0,
    this.totalWins = 0,
    this.totalScore = 0,
    this.bestStreak = 0,
    this.currentStreak = 0,
    this.boundary4Count = 0,
    this.boundary6Count = 0,
    this.wicketCount = 0,
    this.fouls = 0,
    this.lastPlayed,
  });

  PlayerStats copyWith({
    int? totalGames,
    int? totalWins,
    int? totalScore,
    int? bestStreak,
    int? currentStreak,
    int? boundary4Count,
    int? boundary6Count,
    int? wicketCount,
    int? fouls,
    DateTime? lastPlayed,
  }) {
    return PlayerStats(
      totalGames: totalGames ?? this.totalGames,
      totalWins: totalWins ?? this.totalWins,
      totalScore: totalScore ?? this.totalScore,
      bestStreak: bestStreak ?? this.bestStreak,
      currentStreak: currentStreak ?? this.currentStreak,
      boundary4Count: boundary4Count ?? this.boundary4Count,
      boundary6Count: boundary6Count ?? this.boundary6Count,
      wicketCount: wicketCount ?? this.wicketCount,
      fouls: fouls ?? this.fouls,
      lastPlayed: lastPlayed ?? this.lastPlayed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalGames': totalGames,
      'totalWins': totalWins,
      'totalScore': totalScore,
      'bestStreak': bestStreak,
      'currentStreak': currentStreak,
      'boundary4Count': boundary4Count,
      'boundary6Count': boundary6Count,
      'wicketCount': wicketCount,
      'fouls': fouls,
      'lastPlayed': lastPlayed?.toIso8601String(),
    };
  }

  factory PlayerStats.fromJson(Map<String, dynamic> json) {
    return PlayerStats(
      totalGames: json['totalGames'] ?? 0,
      totalWins: json['totalWins'] ?? 0,
      totalScore: json['totalScore'] ?? 0,
      bestStreak: json['bestStreak'] ?? 0,
      currentStreak: json['currentStreak'] ?? 0,
      boundary4Count: json['boundary4Count'] ?? 0,
      boundary6Count: json['boundary6Count'] ?? 0,
      wicketCount: json['wicketCount'] ?? 0,
      fouls: json['fouls'] ?? 0,
      lastPlayed: json['lastPlayed'] != null ? DateTime.parse(json['lastPlayed']) : null,
    );
  }
}