import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/ui/bottom_navigation.dart';
import '../constants/app_theme.dart';
import '../providers/achievement_provider.dart';
import '../models/achievement.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});

  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final Map<AchievementCategory, String> _categoryNames = {
    AchievementCategory.gameplay: 'Gameplay',
    AchievementCategory.scoring: 'Scoring',
    AchievementCategory.streaks: 'Streaks',
    AchievementCategory.milestones: 'Milestones',
    AchievementCategory.special: 'Special',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: AchievementCategory.values.length + 1, // +1 for "All"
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
    return Consumer<AchievementProvider>(
      builder: (context, achievementProvider, child) {
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: AppTheme.backgroundGradient,
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(achievementProvider),
                  _buildTabBar(),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildAllAchievements(achievementProvider),
                        ...AchievementCategory.values.map(
                          (category) => _buildCategoryAchievements(
                            achievementProvider,
                            category,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: const BottomNavigation(currentIndex: 3),
        );
      },
    );
  }

  Widget _buildHeader(AchievementProvider achievementProvider) {
    final unlockedCount = achievementProvider.unlockedAchievements.length;
    final totalCount = achievementProvider.achievements.length;
    final completionPercentage = achievementProvider.completionPercentage;

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.military_tech,
                size: 32,
                color: AppTheme.sunshineYellow,
              ),
              const SizedBox(width: 12),
              Text(
                'Achievements',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.sunshineYellow.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.sunshineYellow.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  '${achievementProvider.totalPoints} pts',
                  style: const TextStyle(
                    color: AppTheme.sunshineYellow,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$unlockedCount / $totalCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: completionPercentage,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      completionPercentage == 1.0
                          ? AppTheme.sunshineYellow
                          : AppTheme.primaryBlue,
                    ),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicator: BoxDecoration(
          color: AppTheme.primaryBlue.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white.withOpacity(0.6),
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.normal,
        ),
        tabs: [
          const Tab(text: 'All'),
          ...AchievementCategory.values.map(
            (category) => Tab(text: _categoryNames[category]),
          ),
        ],
      ),
    );
  }

  Widget _buildAllAchievements(AchievementProvider achievementProvider) {
    return _buildAchievementList(
      achievementProvider.achievements,
      "All Achievements",
    );
  }

  Widget _buildCategoryAchievements(
    AchievementProvider achievementProvider,
    AchievementCategory category,
  ) {
    final achievements = achievementProvider.getAchievementsByCategory(category);
    return _buildAchievementList(
      achievements,
      _categoryNames[category] ?? category.name,
    );
  }

  Widget _buildAchievementList(List<Achievement> achievements, String title) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Expanded(
            child: achievements.isEmpty
                ? Center(
                    child: Text(
                      'No achievements in this category yet',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 16,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: achievements.length,
                    itemBuilder: (context, index) {
                      return _buildAchievementCard(
                        achievements[index],
                        index,
                      ).animate().fadeIn(
                        delay: Duration(milliseconds: index * 100),
                        duration: const Duration(milliseconds: 300),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(Achievement achievement, int index) {
    final isUnlocked = achievement.isUnlocked;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isUnlocked
              ? [
                  achievement.color.withOpacity(0.2),
                  achievement.color.withOpacity(0.1),
                ]
              : [
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.05),
                ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked
              ? achievement.color.withOpacity(0.3)
              : Colors.white.withOpacity(0.2),
          width: isUnlocked ? 2 : 1,
        ),
        boxShadow: isUnlocked
            ? [
                BoxShadow(
                  color: achievement.color.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isUnlocked
                  ? achievement.color.withOpacity(0.2)
                  : Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: isUnlocked
                    ? achievement.color.withOpacity(0.5)
                    : Colors.white.withOpacity(0.3),
              ),
            ),
            child: Center(
              child: Text(
                achievement.emoji,
                style: TextStyle(
                  fontSize: 24,
                  color: isUnlocked ? null : Colors.white.withOpacity(0.3),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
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
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isUnlocked
                              ? Colors.white
                              : Colors.white.withOpacity(0.6),
                        ),
                      ),
                    ),
                    if (isUnlocked) ...[
                      Icon(
                        Icons.check_circle,
                        color: achievement.color,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${achievement.points}',
                        style: TextStyle(
                          color: achievement.color,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ] else ...[
                      Text(
                        '${achievement.points}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  achievement.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: isUnlocked
                        ? Colors.white.withOpacity(0.8)
                        : Colors.white.withOpacity(0.5),
                  ),
                ),
                if (isUnlocked && achievement.unlockedAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Unlocked ${_formatDate(achievement.unlockedAt!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: achievement.color.withOpacity(0.8),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'just now';
    }
  }
}
