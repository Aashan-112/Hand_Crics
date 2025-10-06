import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/models/achievement.dart';
import '../lib/providers/achievement_provider.dart';

void main() {
  group('Achievement System Tests', () {
    test('Achievement model should create correctly', () {
      const achievement = Achievement(
        type: AchievementType.firstGame,
        id: 'test',
        title: 'Test Achievement',
        description: 'Test description',
        emoji: '🏏',
        color: Color(0xFF3B82F6),
        category: AchievementCategory.gameplay,
      );
      
      expect(achievement.title, 'Test Achievement');
      expect(achievement.isUnlocked, false);
      expect(achievement.currentProgress, 0);
    });

    test('PlayerStats should update correctly', () {
      const stats = PlayerStats();
      final updatedStats = stats.copyWith(
        totalGames: 1,
        totalScore: 10,
      );
      
      expect(updatedStats.totalGames, 1);
      expect(updatedStats.totalScore, 10);
    });

    test('Achievement should serialize and deserialize correctly', () {
      const original = Achievement(
        type: AchievementType.firstWin,
        id: 'first_win',
        title: 'Victory!',
        description: 'Win your first game',
        emoji: '🏆',
        color: Color(0xFFFBBF24),
        category: AchievementCategory.gameplay,
        points: 10,
      );
      
      final json = original.toJson();
      final restored = Achievement.fromJson(json);
      
      expect(restored.title, original.title);
      expect(restored.description, original.description);
      expect(restored.points, original.points);
    });
  });
}
