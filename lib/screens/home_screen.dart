import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import '../config/theme.dart';
import '../constants/design_system.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/game_mode_card.dart';
import '../widgets/animated_background.dart';
import '../providers/achievement_provider.dart';
import '../providers/settings_provider.dart';

class GameModeConfig {
  final String title;
  final String description;
  final String emoji;
  final Color color;
  final String route;

  GameModeConfig(this.title, this.description, this.emoji, this.color, this.route);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _playerNameController = TextEditingController();
  final TextEditingController _roomCodeController = TextEditingController();
  late AnimationController _heroAnimationController;
  late AnimationController _cardAnimationController;
  late AnimationController _3dAnimationController;
  
  @override
  void initState() {
    super.initState();
    _heroAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    
    _cardAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    
    _3dAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }
  
  @override
  void dispose() {
    _heroAnimationController.dispose();
    _cardAnimationController.dispose();
    _3dAnimationController.dispose();
    _playerNameController.dispose();
    _roomCodeController.dispose();
    super.dispose();
  }
  
  String _generateRoomId() {
    const characters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    String result = '';
    for (int i = 0; i < 6; i++) {
      result += characters[(random + i) % characters.length];
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < DesignSystem.mobileBreakpoint;
    
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) {
        if (!didPop) {
          _showExitAppDialog(context);
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            const AnimatedBackground(),
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(
                  bottom: 100,
                  left: isSmallScreen ? 16 : 20,
                  right: isSmallScreen ? 16 : 20,
                  top: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _build3DHeroSection(isSmallScreen),
                    const SizedBox(height: 40),
                    _buildModernGameModes(isSmallScreen),
                    const SizedBox(height: 30),
                    _buildQuickActions(isSmallScreen),
                  ],
                ),
              ),
            ),
            // Settings button
            Positioned(
              top: 40,
              right: 20,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(25),
onTap: () => context.push('/settings'),
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(
                        Icons.settings,
                        color: AppTheme.primaryBlue,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: const BottomNav(currentIndex: 0),
      ),
    );
  }
  
  Widget _build3DHeroSection(bool isSmallScreen) {
    return AnimatedBuilder(
      animation: _heroAnimationController,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          height: isSmallScreen ? 280 : 340,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 3D Background layers
              ...List.generate(3, (index) {
                final depth = (index + 1) * 0.3;
                final rotation = _heroAnimationController.value * 2 * pi * (index + 1) * 0.1;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(rotation)
                    ..translate(0.0, sin(_heroAnimationController.value * 2 * pi + index) * 5, depth * 50),
                  child: Container(
                    width: 300 - (index * 40),
                    height: 300 - (index * 40),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(150),
                      gradient: RadialGradient(
                        colors: [
                          AppTheme.primaryBlue.withOpacity(0.1 - index * 0.03),
                          AppTheme.hotPink.withOpacity(0.05 - index * 0.01),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                );
              }),
              
              // Main 3D Hero Container
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateX(sin(_heroAnimationController.value * 2 * pi) * 0.1)
                  ..rotateY(cos(_heroAnimationController.value * 2 * pi) * 0.05),
                child: Container(
                  width: double.infinity,
                  height: isSmallScreen ? 240 : 280,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.primaryBlue,
                        AppTheme.hotPink,
                        AppTheme.sunshineYellow,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryBlue.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 40,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // 3D Floating Cricket Ball
                        Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..translate(
                              sin(_heroAnimationController.value * 2 * pi) * 10,
                              cos(_heroAnimationController.value * 2 * pi) * 8,
                            ),
                          child: Container(
                            width: isSmallScreen ? 60 : 80,
                            height: isSmallScreen ? 60 : 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  Colors.white,
                                  Colors.grey[200]!,
                                  Colors.grey[300]!,
                                ],
                                stops: const [0.0, 0.7, 1.0],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                '🏏',
                                style: TextStyle(fontSize: isSmallScreen ? 30 : 40),
                              ),
                            ),
                          ),
                        ),
                        
                        SizedBox(height: isSmallScreen ? 12 : 20),
                        
                        // 3D Title with shimmer
                        Shimmer.fromColors(
                          baseColor: Colors.white,
                          highlightColor: Colors.white.withOpacity(0.7),
                          child: Text(
                            'WICKET WHIZ',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 24 : 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.3),
                                  offset: const Offset(0, 4),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        SizedBox(height: isSmallScreen ? 4 : 8),
                        
                        Text(
                          'Kids Championship',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 14 : 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.9),
                            letterSpacing: 1.5,
                          ),
                        ),
                        
                        SizedBox(height: isSmallScreen ? 12 : 20),
                        
                        // 3D Action Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _build3DActionButton(
                              '⚡', 
                              'QUICK PLAY',
                              AppTheme.grassGreen,
                              () => _startQuickGame(context),
                              isSmallScreen,
                            ),
                            _build3DActionButton(
                              '🏆', 
                              'TOURNAMENT',
                              AppTheme.vibrantOrange,
                              () => context.go('/tournament'),
                              isSmallScreen,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        )
            .animate()
            .fadeIn(duration: 800.ms)
            .slideY(begin: -0.3, end: 0, duration: 1000.ms, curve: Curves.elasticOut);
      },
    );
  }
  
  Widget _build3DActionButton(String emoji, String text, Color color, VoidCallback onTap, bool isSmallScreen) {
    return AnimatedBuilder(
      animation: _cardAnimationController,
      builder: (context, child) {
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.002)
            ..rotateY(sin(_cardAnimationController.value * 2 * pi + text.hashCode) * 0.05),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onTap,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 12 : 18,
                  vertical: isSmallScreen ? 8 : 14,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color,
                      color.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      emoji,
                      style: TextStyle(fontSize: isSmallScreen ? 16 : 22),
                    ),
                    SizedBox(height: isSmallScreen ? 2 : 4),
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 8 : 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildBadge(String text, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? DesignSystem.spacingSM : DesignSystem.spacingMD,
        vertical: DesignSystem.spacingXS,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(DesignSystem.radiusXL),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: DesignSystem.captionMD.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: isSmallScreen ? 11 : 12,
        ),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }
  
  Widget _buildStatsCard(bool isSmallScreen) {
    return Consumer<AchievementProvider>(
      builder: (context, achievements, child) {
        final stats = achievements.playerStats;
        final level = _calculateLevel(achievements.totalPoints);
        
        return Container(
          padding: EdgeInsets.all(isSmallScreen ? DesignSystem.spacingMD : DesignSystem.spacingLG),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
            boxShadow: DesignSystem.shadowLG,
            border: Border.all(
              color: Colors.grey[200]!,
              width: 1,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.analytics_rounded,
                    color: AppTheme.primaryBlue,
                    size: isSmallScreen ? 20 : 24,
                  ),
                  SizedBox(width: DesignSystem.spacingSM),
                  Text(
                    'Your Stats',
                    style: DesignSystem.headingMD.copyWith(
                      fontSize: isSmallScreen ? 16 : 18,
                    ),
                  ),
                ],
              ),
              SizedBox(height: DesignSystem.spacingLG),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(child: _buildStatItem('${stats.totalGames}', 'Games', AppTheme.primaryBlue, isSmallScreen)),
                  SizedBox(width: DesignSystem.spacingSM),
                  Expanded(child: _buildStatItem('${stats.totalWins}', 'Wins', AppTheme.successColor, isSmallScreen)),
                  SizedBox(width: DesignSystem.spacingSM),
                  Expanded(child: _buildStatItem('$level', 'Level', AppTheme.warningColor, isSmallScreen)),
                  SizedBox(width: DesignSystem.spacingSM),
                  Expanded(child: _buildStatItem('${stats.bestStreak}', 'Streak', AppTheme.hotPink, isSmallScreen)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
  
  int _calculateLevel(int totalPoints) {
    // Simple level calculation: every 100 points = 1 level
    return (totalPoints / 100).floor() + 1;
  }
  
  Widget _buildStatItem(String value, String label, Color color, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? DesignSystem.spacingSM : DesignSystem.spacingMD),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(DesignSystem.radiusMD),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: DesignSystem.displaySM.copyWith(
              fontSize: isSmallScreen ? 20 : 24,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          SizedBox(height: DesignSystem.spacingXS),
          Text(
            label,
            style: DesignSystem.captionMD.copyWith(
              fontSize: isSmallScreen ? 10 : 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  Widget _buildPlayerNameCard(bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? DesignSystem.spacingMD : DesignSystem.spacingLG),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(isSmallScreen ? DesignSystem.spacingMD : DesignSystem.spacingLG),
          child: Column(
            children: [
              Text(
                'Welcome, Champion! 🎮',
                style: DesignSystem.headingLG.copyWith(
                  fontSize: isSmallScreen ? 20 : 24,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: DesignSystem.spacingXS),
              Text(
                'Enter your name to start your cricket adventure',
                style: DesignSystem.bodyMD.copyWith(
                  color: Colors.grey[600],
                  fontSize: isSmallScreen ? 13 : 14,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: DesignSystem.spacingLG),
              TextField(
                controller: _playerNameController,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isSmallScreen ? 18 : 20,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  hintText: 'Your awesome name...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppTheme.primaryBlue,
                      width: 2,
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: DesignSystem.spacingLG,
                    vertical: DesignSystem.spacingMD,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildQuickPlaySection(bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? DesignSystem.spacingMD : DesignSystem.spacingLG),
      child: Column(
        children: [
          Text(
            'Quick Play',
            style: DesignSystem.displaySM.copyWith(
              fontSize: isSmallScreen ? 24 : 28,
              foreground: Paint()
                ..shader = AppTheme.primaryGradient.createShader(
                  const Rect.fromLTWH(0, 0, 200, 70),
                ),
            ),
          ),
          SizedBox(height: DesignSystem.spacingXS),
          Text(
            'Choose your game mode',
            style: DesignSystem.bodyMD.copyWith(
              color: Colors.grey[600],
              fontSize: isSmallScreen ? 13 : 14,
            ),
          ),
          SizedBox(height: DesignSystem.spacingLG),
          GameModeCard(
            title: 'Quick Match',
            description: 'Jump into a fast game vs computer',
            emoji: '⚡',
            difficulty: 'Easy',
            players: '1v1',
            timeEstimate: '2-3 min',
            gradient: AppTheme.primaryGradient,
            onTap: () {
              final playerName = _playerNameController.text.isEmpty 
                  ? 'Player' 
                  : _playerNameController.text;
              context.go('/game/quick?player=$playerName&mode=computer&difficulty=easy');
            },
          ),
          const SizedBox(height: 16),
          GameModeCard(
            title: 'Championship',
            description: 'Play against tough AI opponents',
            emoji: '🏆',
            difficulty: 'Hard',
            players: '1v1',
            timeEstimate: '5-8 min',
            gradient: AppTheme.accentGradient,
            onTap: () {
              final playerName = _playerNameController.text.isEmpty 
                  ? 'Player' 
                  : _playerNameController.text;
              context.go('/game/championship?player=$playerName&mode=computer&difficulty=hard');
            },
          ),
          const SizedBox(height: 16),
          GameModeCard(
            title: 'Practice Mode',
            description: 'Perfect your hand cricket skills',
            emoji: '🎯',
            difficulty: 'Custom',
            players: 'Solo',
            timeEstimate: 'Unlimited',
            gradient: AppTheme.successGradient,
            onTap: () {
              final playerName = _playerNameController.text.isEmpty 
                  ? 'Player' 
                  : _playerNameController.text;
              context.go('/game/practice?player=$playerName&mode=practice');
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildMultiplayerCard(bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? DesignSystem.spacingMD : DesignSystem.spacingLG),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.people, size: 28, color: AppTheme.hotPink),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      'Play with Friends',
                      style: Theme.of(context).textTheme.headlineLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  final playerName = _playerNameController.text.isEmpty 
                      ? 'Player' 
                      : _playerNameController.text;
                  final roomId = _generateRoomId();
                  _showRoomCreatedDialog(context, roomId, playerName);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 60),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline, size: 24),
                    SizedBox(width: 12),
                    Text('Create New Room'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _roomCodeController,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
                maxLength: 6,
                decoration: InputDecoration(
                  hintText: 'ENTER CODE',
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_roomCodeController.text.isNotEmpty) {
                    final playerName = _playerNameController.text.isEmpty 
                        ? 'Player' 
                        : _playerNameController.text;
                    final roomId = _roomCodeController.text.trim().toUpperCase();
                    context.go('/room/$roomId?player=$playerName&host=false');
                  } else {
                    _showErrorDialog(context, 'Room Code Required', 'Please enter a room code to join a game.');
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.grassGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 60),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.login, size: 24),
                    SizedBox(width: 12),
                    Text('Join Room'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildFeatureCards(bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? DesignSystem.spacingMD : DesignSystem.spacingLG),
      child: Row(
        children: [
          Expanded(
            child: _buildFeatureCard(
              icon: Icons.emoji_events,
              title: 'Tournaments',
              subtitle: 'Compete & Win',
              badge: '3 Active',
              color: AppTheme.warningColor,
              onTap: () => context.go('/tournament'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Consumer<AchievementProvider>(
              builder: (context, achievements, child) {
                return _buildFeatureCard(
                  icon: Icons.military_tech,
                  title: 'Achievements',
                  subtitle: 'Unlock Rewards',
                  badge: '${achievements.unlockedAchievements.length}/${achievements.achievements.length}',
                  color: AppTheme.player1Color,
                  onTap: () => context.go('/achievements'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String badge,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildHowToPlayCard(bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? DesignSystem.spacingMD : DesignSystem.spacingLG),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, size: 24, color: AppTheme.warningColor),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      'How to Play',
                      style: Theme.of(context).textTheme.headlineLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildHowToPlayStep('🖐️', 'Choose fingers (0-5) to make your play'),
              const SizedBox(height: 12),
              _buildHowToPlayStep('⚡', 'Reveal simultaneously with opponent'),
              const SizedBox(height: 12),
              _buildHowToPlayStep('❌', 'Same number = FOUL! Round ends'),
              const SizedBox(height: 12),
              _buildHowToPlayStep('🏃', 'Different numbers = Add for runs!'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.successColor.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: _buildHowToPlayStep('🏆', 'First to target score wins!', isHighlight: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildHowToPlayStep(String emoji, String text, {bool isHighlight = false}) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 32)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: isHighlight ? 16 : 14,
              fontWeight: isHighlight ? FontWeight.w900 : FontWeight.w600,
              color: isHighlight ? AppTheme.successColor : null,
            ),
          ),
        ),
      ],
    );
  }
  
  void _showRoomCreatedDialog(BuildContext context, String roomId, String playerName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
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
                    gradient: AppTheme.successGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.successColor.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Room Created Successfully!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Room Code',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        roomId,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.primaryBlue,
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Share this code with your friends!',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.white.withOpacity(0.3)),
                          ),
                        ),
                        child: const Text(
                          'Copy Code',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          context.go('/room/$roomId?player=$playerName&host=true');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Enter Room',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  void _showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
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
                    color: Colors.red.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.red.withOpacity(0.3), width: 2),
                  ),
                  child: const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Got it!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildModernGameModes(bool isSmallScreen) {
    return Column(
      children: [
        Text(
          'Choose Your Adventure',
          style: TextStyle(
            fontSize: isSmallScreen ? 22 : 28,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.3),
                offset: const Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
        )
            .animate(delay: 200.ms)
            .fadeIn(duration: 600.ms)
            .slideX(begin: -0.3, end: 0, duration: 800.ms),
        
        const SizedBox(height: 24),
        
        // Game Mode Cards
        ...[
          GameModeConfig('Quick Match', 'Fast 5-minute game vs AI', '⚡', AppTheme.grassGreen, '/game/quick'),
          GameModeConfig('Championship', 'Tournament style play', '🏆', AppTheme.vibrantOrange, '/tournament'),
          GameModeConfig('Practice Mode', 'Perfect your skills', '🎯', AppTheme.primaryBlue, '/game/practice'),
        ].asMap().entries.map((entry) {
          final index = entry.key;
          final mode = entry.value;
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _build3DGameModeCard(
              mode.title,
              mode.description,
              mode.emoji,
              mode.color,
              () => _navigateToGameMode(context, mode.route, mode.title),
              isSmallScreen,
              index,
            ),
          );
        }).toList(),
      ],
    );
  }
  
  Widget _build3DGameModeCard(String title, String description, String emoji, Color color, VoidCallback onTap, bool isSmallScreen, int index) {
    return AnimatedBuilder(
      animation: _3dAnimationController,
      builder: (context, child) {
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(sin(_3dAnimationController.value * 2 * pi + index) * 0.02),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onTap,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.15),
                      Colors.white.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: isSmallScreen ? 60 : 80,
                      height: isSmallScreen ? 60 : 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color, color.withOpacity(0.7)],
                        ),
                        borderRadius: BorderRadius.circular(isSmallScreen ? 15 : 20),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          emoji,
                          style: TextStyle(fontSize: isSmallScreen ? 28 : 36),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 20),
                    
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 18 : 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            description,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 14 : 16,
                              color: Colors.white.withOpacity(0.7),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white.withOpacity(0.5),
                      size: isSmallScreen ? 16 : 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    )
        .animate(delay: Duration(milliseconds: 300 + (index * 200)))
        .fadeIn(duration: 600.ms)
        .slideX(begin: 0.3, end: 0, duration: 800.ms, curve: Curves.easeOut);
  }
  
  Widget _buildQuickActions(bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: isSmallScreen ? 18 : 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  Icons.leaderboard,
                  'Leaderboard',
                  AppTheme.hotPink,
                  () => context.go('/leaderboard'),
                  isSmallScreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  Icons.emoji_events,
                  'Achievements',
                  AppTheme.sunshineYellow,
                  () => context.go('/achievements'),
                  isSmallScreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  Icons.settings,
                  'Settings',
                  AppTheme.primaryBlue,
                  () => context.go('/settings'),
                  isSmallScreen,
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate(delay: 800.ms)
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.3, end: 0, duration: 800.ms);
  }
  
  Widget _buildQuickActionButton(IconData icon, String label, Color color, VoidCallback onTap, bool isSmallScreen) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withOpacity(0.3),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: color,
                size: isSmallScreen ? 20 : 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: isSmallScreen ? 10 : 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _startQuickGame(BuildContext context) {
    final playerName = _playerNameController.text.isEmpty ? 'Player' : _playerNameController.text;
    context.go('/game/quick?player=$playerName&mode=computer&difficulty=easy');
  }
  
  void _navigateToGameMode(BuildContext context, String route, String mode) {
    final playerName = _playerNameController.text.isEmpty ? 'Player' : _playerNameController.text;
    if (route.contains('/game/')) {
      context.go('$route?player=$playerName&mode=computer&difficulty=easy');
    } else {
      context.go(route);
    }
  }
  
  void _showExitAppDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Exit App?',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Are you sure you want to exit Wicket Whiz Kids?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              onPressed: () => SystemNavigator.pop(),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
              child: const Text('Exit', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
