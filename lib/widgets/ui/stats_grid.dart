import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_theme.dart';

class StatsGrid extends StatelessWidget {
  final int gamesPlayed;
  final int gamesWon;
  final int currentLevel;
  final int winStreak;

  const StatsGrid({
    super.key,
    required this.gamesPlayed,
    required this.gamesWon,
    required this.currentLevel,
    required this.winStreak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 25,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: const BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.all(Radius.circular(2)),
            ),
          ),
          Row(
            children: [
              _buildStatItem(
                value: gamesPlayed.toString(),
                label: 'Games',
                color: AppTheme.primary,
                index: 0,
              ),
              _buildStatItem(
                value: gamesWon.toString(),
                label: 'Wins',
                color: AppTheme.success,
                index: 1,
              ),
              _buildStatItem(
                value: currentLevel.toString(),
                label: 'Level',
                color: AppTheme.warning,
                index: 2,
              ),
              _buildStatItem(
                value: winStreak.toString(),
                label: 'Streak',
                color: AppTheme.accent,
                index: 3,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String value,
    required String label,
    required Color color,
    required int index,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ).animate(delay: (index * 100).ms)
            .fadeIn(duration: 600.ms)
            .scale(begin: const Offset(0.5, 0.5), curve: Curves.elasticOut),
          const SizedBox(height: 8),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.grey[600],
              letterSpacing: 1,
            ),
          ).animate(delay: (index * 100 + 200).ms)
            .fadeIn(duration: 400.ms)
            .slideY(begin: 0.3),
        ],
      ),
    );
  }
}