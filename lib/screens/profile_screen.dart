import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/bottom_nav.dart';
import '../config/theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Map<String, dynamic> playerStats = {
    'username': 'Cricket Champion',
    'level': 15,
    'xp': 2450,
    'xpToNext': 550,
    'globalRank': 12,
    'weeklyRank': 5,
    'totalWins': 78,
    'totalLosses': 23,
    'bestStreak': 12,
    'currentStreak': 5,
    'totalScore': 24500,
    'averageScore': 135,
    'gamesPlayed': 101,
    'achievements': [
      {'id': 'first_win', 'name': 'First Victory', 'desc': 'Win your first game', 'unlocked': true, 'icon': '🏆'},
      {'id': 'streak_5', 'name': 'Hot Hand', 'desc': 'Win 5 games in a row', 'unlocked': true, 'icon': '🔥'},
      {'id': 'score_1000', 'name': 'Big Score', 'desc': 'Score over 1000 points', 'unlocked': true, 'icon': '⭐'},
      {'id': 'games_50', 'name': 'Dedicated Player', 'desc': 'Play 50 games', 'unlocked': true, 'icon': '💪'},
      {'id': 'streak_10', 'name': 'Unstoppable', 'desc': 'Win 10 games in a row', 'unlocked': true, 'icon': '⚡'},
      {'id': 'top_10', 'name': 'Elite Player', 'desc': 'Reach top 10 ranking', 'unlocked': true, 'icon': '👑'},
      {'id': 'games_100', 'name': 'Century', 'desc': 'Play 100 games', 'unlocked': true, 'icon': '💯'},
      {'id': 'perfect_game', 'name': 'Perfect Game', 'desc': 'Win without losing a round', 'unlocked': false, 'icon': '✨'},
      {'id': 'streak_20', 'name': 'Legendary', 'desc': 'Win 20 games in a row', 'unlocked': false, 'icon': '🌟'},
      {'id': 'top_3', 'name': 'Podium Finish', 'desc': 'Reach top 3 ranking', 'unlocked': false, 'icon': '🥉'},
    ]
  };

  @override
  Widget build(BuildContext context) {
    final winRate = ((playerStats['totalWins'] / playerStats['gamesPlayed']) * 100).round();
    final achievements = playerStats['achievements'] as List;
    final unlockedAchievements = achievements.where((a) => a['unlocked'] == true).length;
    final totalAchievements = achievements.length;
    final xpProgress = playerStats['xp'] / (playerStats['xp'] + playerStats['xpToNext']);

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) {
        if (!didPop) {
          context.go('/');
        }
      },
      child: Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Column(
        children: [
          // Header with gradient
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.go('/'),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.2),
                        padding: const EdgeInsets.all(8),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Profile',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
onPressed: () => context.push('/settings'),
                      icon: const Icon(Icons.settings, color: Colors.white),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.2),
                        padding: const EdgeInsets.all(8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Player Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: AppTheme.primaryGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryBlue.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Avatar and basic info
                        Row(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppTheme.accentGradient,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  '🏏',
                                  style: TextStyle(fontSize: 32),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    playerStats['username'],
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Level ${playerStats['level']}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white.withOpacity(0.8),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // XP Progress
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '${playerStats['xp']} XP',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.8),
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            '${playerStats['xpToNext']} to next level',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.8),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      LinearProgressIndicator(
                                        value: xpProgress,
                                        backgroundColor: Colors.white.withOpacity(0.3),
                                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                        minHeight: 8,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: const Duration(milliseconds: 600)).scale(),

                  const SizedBox(height: 24),

                  // Stats Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                    children: [
                      _buildStatCard('Global Rank', '#${playerStats['globalRank']}', Icons.emoji_events, AppTheme.warningColor),
                      _buildStatCard('Weekly Rank', '#${playerStats['weeklyRank']}', Icons.electric_bolt, AppTheme.vibrantOrange),
                      _buildStatCard('Win Rate', '$winRate%', Icons.trending_up, AppTheme.successColor),
                      _buildStatCard('Current Streak', '${playerStats['currentStreak']}', Icons.local_fire_department, Colors.red),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Detailed Stats
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.white.withOpacity(0.1),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detailed Statistics',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow('Games Played', '${playerStats['gamesPlayed']}'),
                        _buildDetailRow('Total Wins', '${playerStats['totalWins']}'),
                        _buildDetailRow('Total Losses', '${playerStats['totalLosses']}'),
                        _buildDetailRow('Best Streak', '${playerStats['bestStreak']}'),
                        _buildDetailRow('Total Score', '${playerStats['totalScore']}'),
                        _buildDetailRow('Average Score', '${playerStats['averageScore']}'),
                      ],
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 400)),

                  const SizedBox(height: 24),

                  // Recent Achievements
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.white.withOpacity(0.1),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Achievements',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '$unlockedAchievements/$totalAchievements',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 120,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: playerStats['achievements'].length,
                            itemBuilder: (context, index) {
                              final achievement = playerStats['achievements'][index];
                              final isUnlocked = achievement['unlocked'];
                              
                              return Container(
                                width: 100,
                                margin: const EdgeInsets.only(right: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: isUnlocked
                                      ? AppTheme.warningColor.withOpacity(0.2)
                                      : Colors.grey.withOpacity(0.2),
                                  border: Border.all(
                                    color: isUnlocked
                                        ? AppTheme.warningColor.withOpacity(0.5)
                                        : Colors.grey.withOpacity(0.3),
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      achievement['icon'],
                                      style: TextStyle(
                                        fontSize: 24,
                                        color: isUnlocked ? null : Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      achievement['name'],
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: isUnlocked ? Colors.white : Colors.grey,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => context.go('/achievements'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.warningColor,
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'View All Achievements',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 600)),

                  const SizedBox(height: 100), // Space for bottom nav
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNav(currentIndex: 3),
    ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: color,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
