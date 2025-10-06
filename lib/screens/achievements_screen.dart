import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../widgets/animated_background.dart';
import '../providers/achievement_provider.dart';
import '../providers/settings_provider.dart';
import '../models/achievement.dart';
import '../config/theme.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> with TickerProviderStateMixin {
  AchievementCategory _selectedCategory = AchievementCategory.gameplay;
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: AchievementCategory.values.length,
      vsync: this,
    );
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AchievementProvider, SettingsProvider>(
      builder: (context, achievements, settings, child) {
        return PopScope(
          canPop: false,
          onPopInvoked: (bool didPop) {
            if (!didPop) {
              Navigator.of(context).pop();
            }
          },
          child: Scaffold(
          body: Stack(
            children: [
              const AnimatedBackground(),
              SafeArea(
                child: Column(
                  children: [
                    _buildHeader(context, achievements),
                    _buildStatsCard(achievements),
                    _buildCategoryTabs(),
                    Expanded(
                      child: _buildAchievementsList(achievements, settings),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        );
      },
    );
  }
  
  Widget _buildHeader(BuildContext context, AchievementProvider achievements) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  padding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  '🏅 Achievements',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${achievements.totalPoints} XP',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.2),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progress: ${achievements.unlockedAchievements.length}/${achievements.achievements.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: achievements.completionPercentage,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 6,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(achievements.completionPercentage * 100).toInt()}% Complete',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatsCard(AchievementProvider achievements) {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                'Total Games',
                '${achievements.playerStats.totalGames}',
                Icons.sports_esports,
                AppTheme.primaryBlue,
              ),
              _buildStatDivider(),
              _buildStatItem(
                'Total Wins',
                '${achievements.playerStats.totalWins}',
                Icons.emoji_events,
                AppTheme.successColor,
              ),
              _buildStatDivider(),
              _buildStatItem(
                'Best Streak',
                '${achievements.playerStats.bestStreak}',
                Icons.local_fire_department,
                AppTheme.vibrantOrange,
              ),
              _buildStatDivider(),
              _buildStatItem(
                'Total Score',
                '${achievements.playerStats.totalScore}',
                Icons.stars,
                AppTheme.sunshineYellow,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  
  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 50,
      color: Colors.grey[300],
    );
  }
  
  Widget _buildCategoryTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicator: BoxDecoration(
          color: AppTheme.primaryBlue,
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.grey[600],
        labelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        onTap: (index) {
          setState(() {
            _selectedCategory = AchievementCategory.values[index];
          });
        },
        tabs: AchievementCategory.values.map((category) {
          return Tab(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(_getCategoryName(category)),
            ),
          );
        }).toList(),
      ),
    );
  }
  
  Widget _buildAchievementsList(AchievementProvider achievements, SettingsProvider settings) {
    final categoryAchievements = achievements.getAchievementsByCategory(_selectedCategory);
    
    if (categoryAchievements.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No achievements in this category yet',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: categoryAchievements.length,
      itemBuilder: (context, index) {
        final achievement = categoryAchievements[index];
        return _buildAchievementCard(achievement, settings);
      },
    );
  }
  
  Widget _buildAchievementCard(Achievement achievement, SettingsProvider settings) {
    final isUnlocked = achievement.isUnlocked;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: isUnlocked ? 8 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isUnlocked
              ? BorderSide(color: achievement.color.withOpacity(0.3), width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: isUnlocked
              ? () => _showAchievementDetails(achievement, settings)
              : null,
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Achievement Icon
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isUnlocked
                        ? LinearGradient(
                            colors: [achievement.color, achievement.color.withOpacity(0.7)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : LinearGradient(
                            colors: [Colors.grey[300]!, Colors.grey[400]!],
                          ),
                    boxShadow: isUnlocked
                        ? [
                            BoxShadow(
                              color: achievement.color.withOpacity(0.3),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      achievement.emoji,
                      style: TextStyle(
                        fontSize: 28,
                        color: isUnlocked ? Colors.white : Colors.grey[600],
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Achievement Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              achievement.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: isUnlocked ? Colors.black : Colors.grey[600],
                              ),
                            ),
                          ),
                          if (isUnlocked) ...
                          [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: achievement.color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '+${achievement.points} XP',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: achievement.color,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isUnlocked ? achievement.description : '???',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      if (isUnlocked && achievement.unlockedAt != null) ...
                      [
                        const SizedBox(height: 8),
                        Text(
                          'Unlocked ${_formatDate(achievement.unlockedAt!)}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: achievement.color,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Lock/Unlock Indicator
                Icon(
                  isUnlocked ? Icons.lock_open : Icons.lock,
                  color: isUnlocked ? achievement.color : Colors.grey[400],
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  void _showAchievementDetails(Achievement achievement, SettingsProvider settings) {
    if (settings.hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [achievement.color, achievement.color.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: achievement.color.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    achievement.emoji,
                    style: const TextStyle(
                      fontSize: 40,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                achievement.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                achievement.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: achievement.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '+${achievement.points} Experience Points',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: achievement.color,
                  ),
                ),
              ),
              if (achievement.unlockedAt != null) ...
              [
                const SizedBox(height: 12),
                Text(
                  'Unlocked on ${_formatDate(achievement.unlockedAt!)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: achievement.color,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Awesome!'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  String _getCategoryName(AchievementCategory category) {
    switch (category) {
      case AchievementCategory.gameplay:
        return 'Gameplay';
      case AchievementCategory.scoring:
        return 'Scoring';
      case AchievementCategory.streaks:
        return 'Streaks';
      case AchievementCategory.milestones:
        return 'Milestones';
      case AchievementCategory.special:
        return 'Special';
    }
  }
  
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
