import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/achievement.dart';
import '../constants/app_theme.dart';

class AchievementProvider extends ChangeNotifier {
  List<Achievement> _achievements = [];
  PlayerStats _playerStats = const PlayerStats();
  List<String> _recentlyUnlocked = [];
  
  List<Achievement> get achievements => _achievements;
  PlayerStats get playerStats => _playerStats;
  List<String> get recentlyUnlocked => _recentlyUnlocked;
  
  List<Achievement> get unlockedAchievements => 
      _achievements.where((a) => a.isUnlocked).toList();
  
  int get totalPoints => unlockedAchievements.fold(0, (sum, a) => sum + a.points);
  
  double get completionPercentage => 
      _achievements.isNotEmpty ? unlockedAchievements.length / _achievements.length : 0.0;

  AchievementProvider() {
    _initializeAchievements();
    _loadData();
  }

  void _initializeAchievements() {
    _achievements = [
      // Gameplay achievements
      Achievement(
        type: AchievementType.firstGame,
        id: 'first_game',
        title: 'First Steps',
        description: 'Play your first game',
        emoji: '🏏',
        color: AppTheme.primaryBlue,
        category: AchievementCategory.gameplay,
        points: 5,
      ),
      Achievement(
        type: AchievementType.firstWin,
        id: 'first_win',
        title: 'Victory!',
        description: 'Win your first game',
        emoji: '🏆',
        color: AppTheme.sunshineYellow,
        category: AchievementCategory.gameplay,
        points: 10,
      ),
      
      // Scoring achievements
      Achievement(
        type: AchievementType.boundary4,
        id: 'boundary_4',
        title: 'Four!',
        description: 'Score exactly 4 runs in a round',
        emoji: '🎯',
        color: AppTheme.primaryBlue,
        category: AchievementCategory.scoring,
        points: 15,
      ),
      Achievement(
        type: AchievementType.boundary6,
        id: 'boundary_6',
        title: 'Six!',
        description: 'Score 6 or more runs in a round',
        emoji: '🚀',
        color: AppTheme.hotPink,
        category: AchievementCategory.scoring,
        points: 20,
      ),
      
      // Streak achievements
      Achievement(
        type: AchievementType.streak3,
        id: 'streak_3',
        title: 'Hot Streak',
        description: 'Score 3 rounds in a row without a foul',
        emoji: '🔥',
        color: AppTheme.vibrantOrange,
        category: AchievementCategory.streaks,
        points: 25,
      ),
      Achievement(
        type: AchievementType.streak5,
        id: 'streak_5',
        title: 'On Fire!',
        description: 'Score 5 rounds in a row without a foul',
        emoji: '🌟',
        color: AppTheme.vibrantOrange,
        category: AchievementCategory.streaks,
        points: 50,
      ),
      Achievement(
        type: AchievementType.streak10,
        id: 'streak_10',
        title: 'Unstoppable!',
        description: 'Score 10 rounds in a row without a foul',
        emoji: '⭐',
        color: AppTheme.vibrantOrange,
        category: AchievementCategory.streaks,
        points: 100,
      ),
      
      // Milestone achievements
      Achievement(
        type: AchievementType.milestone10,
        id: 'milestone_10',
        title: 'Getting Started',
        description: 'Score 10 total runs',
        emoji: '📈',
        color: AppTheme.grassGreen,
        category: AchievementCategory.milestones,
        points: 20,
      ),
      Achievement(
        type: AchievementType.milestone25,
        id: 'milestone_25',
        title: 'Quarter Century',
        description: 'Score 25 total runs',
        emoji: '🎖️',
        color: AppTheme.grassGreen,
        category: AchievementCategory.milestones,
        points: 30,
      ),
      Achievement(
        type: AchievementType.milestone50,
        id: 'milestone_50',
        title: 'Half Century',
        description: 'Score 50 total runs',
        emoji: '🏅',
        color: AppTheme.grassGreen,
        category: AchievementCategory.milestones,
        points: 50,
      ),
      Achievement(
        type: AchievementType.milestone100,
        id: 'milestone_100',
        title: 'Century!',
        description: 'Score 100 total runs',
        emoji: '🏆',
        color: AppTheme.grassGreen,
        category: AchievementCategory.milestones,
        points: 100,
      ),
      
      // Special achievements
      Achievement(
        type: AchievementType.perfectGame,
        id: 'perfect_game',
        title: 'Perfect Game',
        description: 'Win a game without a single foul',
        emoji: '💎',
        color: AppTheme.primaryBlue,
        category: AchievementCategory.special,
        points: 150,
      ),
      Achievement(
        type: AchievementType.quickWin,
        id: 'quick_win',
        title: 'Lightning Fast',
        description: 'Win a game in under 10 rounds',
        emoji: '⚡',
        color: AppTheme.sunshineYellow,
        category: AchievementCategory.special,
        points: 75,
      ),
      Achievement(
        type: AchievementType.comeback,
        id: 'comeback',
        title: 'Great Comeback',
        description: 'Win after being behind by 15+ runs',
        emoji: '💪',
        color: AppTheme.hotPink,
        category: AchievementCategory.special,
        points: 100,
      ),
    ];
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load player stats
    final statsJson = prefs.getString('player_stats');
    if (statsJson != null) {
      _playerStats = PlayerStats.fromJson(jsonDecode(statsJson));
    }
    
    // Load achievement progress
    final achievementsJson = prefs.getString('achievements_progress');
    if (achievementsJson != null) {
      final Map<String, dynamic> progressMap = jsonDecode(achievementsJson);
      
      for (int i = 0; i < _achievements.length; i++) {
        final achievement = _achievements[i];
        final progress = progressMap[achievement.id];
        if (progress != null) {
          _achievements[i] = achievement.copyWith(
            isUnlocked: progress['isUnlocked'] ?? false,
            currentProgress: progress['currentProgress'] ?? 0,
            unlockedAt: progress['unlockedAt'] != null 
                ? DateTime.parse(progress['unlockedAt']) 
                : null,
          );
        }
      }
    }
    
    notifyListeners();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Save player stats
    await prefs.setString('player_stats', jsonEncode(_playerStats.toJson()));
    
    // Save achievement progress
    final Map<String, dynamic> progressMap = {};
    for (final achievement in _achievements) {
      progressMap[achievement.id] = {
        'isUnlocked': achievement.isUnlocked,
        'currentProgress': achievement.currentProgress,
        'unlockedAt': achievement.unlockedAt?.toIso8601String(),
      };
    }
    await prefs.setString('achievements_progress', jsonEncode(progressMap));
  }

  void updateGameStats({
    bool? gameCompleted,
    bool? gameWon,
    int? runsScored,
    int? streak,
    bool? isFoul,
    bool? isPerfectGame,
    int? roundsPlayed,
    bool? isComeback,
  }) {
    _playerStats = _playerStats.copyWith(
      totalGames: gameCompleted == true ? _playerStats.totalGames + 1 : null,
      totalWins: gameWon == true ? _playerStats.totalWins + 1 : null,
      totalScore: runsScored != null ? _playerStats.totalScore + runsScored : null,
      bestStreak: streak != null && streak > _playerStats.bestStreak ? streak : null,
      currentStreak: streak,
      boundary4Count: runsScored == 4 ? _playerStats.boundary4Count + 1 : null,
      boundary6Count: runsScored != null && runsScored >= 6 ? _playerStats.boundary6Count + 1 : null,
      fouls: isFoul == true ? _playerStats.fouls + 1 : null,
      lastPlayed: DateTime.now(),
    );

    _checkAchievements(
      gameCompleted: gameCompleted,
      gameWon: gameWon,
      runsScored: runsScored,
      streak: streak,
      isPerfectGame: isPerfectGame,
      roundsPlayed: roundsPlayed,
      isComeback: isComeback,
    );

    _saveData();
    notifyListeners();
  }

  void _checkAchievements({
    bool? gameCompleted,
    bool? gameWon,
    int? runsScored,
    int? streak,
    bool? isPerfectGame,
    int? roundsPlayed,
    bool? isComeback,
  }) {
    final newlyUnlocked = <String>[];

    // Check first game
    if (gameCompleted == true) {
      final achievement = _unlockAchievement(AchievementType.firstGame);
      if (achievement != null) newlyUnlocked.add(achievement.id);
    }

    // Check first win
    if (gameWon == true) {
      final achievement = _unlockAchievement(AchievementType.firstWin);
      if (achievement != null) newlyUnlocked.add(achievement.id);
    }

    // Check scoring achievements
    if (runsScored == 4) {
      final achievement = _unlockAchievement(AchievementType.boundary4);
      if (achievement != null) newlyUnlocked.add(achievement.id);
    }
    if (runsScored != null && runsScored >= 6) {
      final achievement = _unlockAchievement(AchievementType.boundary6);
      if (achievement != null) newlyUnlocked.add(achievement.id);
    }

    // Check streak achievements
    if (streak != null) {
      if (streak >= 3) {
        final achievement = _unlockAchievement(AchievementType.streak3);
        if (achievement != null) newlyUnlocked.add(achievement.id);
      }
      if (streak >= 5) {
        final achievement = _unlockAchievement(AchievementType.streak5);
        if (achievement != null) newlyUnlocked.add(achievement.id);
      }
      if (streak >= 10) {
        final achievement = _unlockAchievement(AchievementType.streak10);
        if (achievement != null) newlyUnlocked.add(achievement.id);
      }
    }

    // Check milestone achievements
    if (_playerStats.totalScore >= 10) {
      final achievement = _unlockAchievement(AchievementType.milestone10);
      if (achievement != null) newlyUnlocked.add(achievement.id);
    }
    if (_playerStats.totalScore >= 25) {
      final achievement = _unlockAchievement(AchievementType.milestone25);
      if (achievement != null) newlyUnlocked.add(achievement.id);
    }
    if (_playerStats.totalScore >= 50) {
      final achievement = _unlockAchievement(AchievementType.milestone50);
      if (achievement != null) newlyUnlocked.add(achievement.id);
    }
    if (_playerStats.totalScore >= 100) {
      final achievement = _unlockAchievement(AchievementType.milestone100);
      if (achievement != null) newlyUnlocked.add(achievement.id);
    }

    // Check special achievements
    if (isPerfectGame == true && gameWon == true) {
      final achievement = _unlockAchievement(AchievementType.perfectGame);
      if (achievement != null) newlyUnlocked.add(achievement.id);
    }
    if (gameWon == true && roundsPlayed != null && roundsPlayed < 10) {
      final achievement = _unlockAchievement(AchievementType.quickWin);
      if (achievement != null) newlyUnlocked.add(achievement.id);
    }
    if (isComeback == true && gameWon == true) {
      final achievement = _unlockAchievement(AchievementType.comeback);
      if (achievement != null) newlyUnlocked.add(achievement.id);
    }

    if (newlyUnlocked.isNotEmpty) {
      _recentlyUnlocked = newlyUnlocked;
      // Clear recently unlocked after some time
      Future.delayed(const Duration(seconds: 5), () {
        _recentlyUnlocked.clear();
        notifyListeners();
      });
    }
  }

  Achievement? _unlockAchievement(AchievementType type) {
    final index = _achievements.indexWhere((a) => a.type == type);
    if (index != -1 && !_achievements[index].isUnlocked) {
      _achievements[index] = _achievements[index].copyWith(
        isUnlocked: true,
        currentProgress: _achievements[index].maxProgress,
        unlockedAt: DateTime.now(),
      );
      return _achievements[index];
    }
    return null;
  }

  Achievement? getAchievement(AchievementType type) {
    return _achievements.firstWhere((a) => a.type == type);
  }

  List<Achievement> getAchievementsByCategory(AchievementCategory category) {
    return _achievements.where((a) => a.category == category).toList();
  }

  void clearRecentlyUnlocked() {
    _recentlyUnlocked.clear();
    notifyListeners();
  }

  Future<void> resetAll() async {
    _playerStats = const PlayerStats();
    _initializeAchievements();
    _recentlyUnlocked.clear();
    await _saveData();
    notifyListeners();
  }
}