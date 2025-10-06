import 'player.dart';

enum GamePhase { selecting, revealing, result, finished }

// AchievementType moved to models/achievement.dart

class GameModeConfig {
  final String title;
  final String description;
  final String icon;
  final String difficulty;
  final String players;
  final String timeEstimate;
  final bool isPopular;
  final String gradientClass;

  const GameModeConfig({
    required this.title,
    required this.description,
    required this.icon,
    required this.difficulty,
    required this.players,
    required this.timeEstimate,
    this.isPopular = false,
    required this.gradientClass,
  });
}

class RoundResult {
  final bool isFoul;
  final int? runs;
  final String? winner;

  const RoundResult({
    required this.isFoul,
    this.runs,
    this.winner,
  });
}

class GameState {
  final GamePhase phase;
  final Player player1;
  final Player player2;
  final RoundResult? lastRoundResult;
  final int targetScore;
  final int streak;
  final bool isComputerMode;
  final String roomId;

  const GameState({
    required this.phase,
    required this.player1,
    required this.player2,
    this.lastRoundResult,
    required this.targetScore,
    this.streak = 0,
    required this.isComputerMode,
    required this.roomId,
  });

  GameState copyWith({
    GamePhase? phase,
    Player? player1,
    Player? player2,
    RoundResult? lastRoundResult,
    int? targetScore,
    int? streak,
    bool? isComputerMode,
    String? roomId,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      player1: player1 ?? this.player1,
      player2: player2 ?? this.player2,
      lastRoundResult: lastRoundResult ?? this.lastRoundResult,
      targetScore: targetScore ?? this.targetScore,
      streak: streak ?? this.streak,
      isComputerMode: isComputerMode ?? this.isComputerMode,
      roomId: roomId ?? this.roomId,
    );
  }

  bool get isGameFinished => player1.score >= targetScore || player2.score >= targetScore;
  
  String? get winner {
    if (!isGameFinished) return null;
    return player1.score >= targetScore ? player1.name : player2.name;
  }
}