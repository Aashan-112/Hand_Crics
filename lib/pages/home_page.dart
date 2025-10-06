import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';

import '../constants/app_theme.dart';
import '../widgets/ui/gradient_card.dart';
import '../widgets/ui/game_mode_card.dart';
import '../widgets/ui/bottom_navigation.dart';
import '../widgets/ui/stats_grid.dart';
import '../models/game_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final TextEditingController _playerNameController = TextEditingController();
  final TextEditingController _roomCodeController = TextEditingController();
  late TabController _tabController;

  static const _uuid = Uuid();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _playerNameController.dispose();
    _roomCodeController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  String _generateRoomCode() {
    return _uuid.v4().substring(0, 6).toUpperCase();
  }

  void _handleCreateRoom() {
    if (_playerNameController.text.trim().isEmpty) return;
    final roomCode = _generateRoomCode();
    context.push('/room/$roomCode?player=${Uri.encodeComponent(_playerNameController.text)}&host=true');
  }

  void _handleJoinRoom() {
    if (_playerNameController.text.trim().isEmpty || _roomCodeController.text.trim().isEmpty) return;
    context.push('/room/${_roomCodeController.text.toUpperCase()}?player=${Uri.encodeComponent(_playerNameController.text)}');
  }

  void _handleQuickPlay(GameModeConfig mode) {
    final playerName = _playerNameController.text.trim().isEmpty ? 'Player' : _playerNameController.text.trim();
    String path;
    
    switch (mode.title) {
      case 'Quick Match':
        path = '/game/quick?player=${Uri.encodeComponent(playerName)}&mode=computer&difficulty=easy';
        break;
      case 'Championship':
        path = '/game/championship?player=${Uri.encodeComponent(playerName)}&mode=computer&difficulty=hard';
        break;
      case 'Practice Mode':
        path = '/game/practice?player=${Uri.encodeComponent(playerName)}&mode=practice';
        break;
      default:
        return;
    }
    
    context.push(path);
  }

  @override
  Widget build(BuildContext context) {
    final quickPlayModes = [
      GameModeConfig(
        title: 'Quick Match',
        description: 'Jump into a fast game vs computer',
        icon: '⚡',
        difficulty: 'Easy',
        players: '1v1',
        timeEstimate: '2-3 min',
        isPopular: true,
        gradientClass: 'primary',
      ),
      GameModeConfig(
        title: 'Championship',
        description: 'Play against tough AI opponents',
        icon: '🏆',
        difficulty: 'Hard',
        players: '1v1',
        timeEstimate: '5-8 min',
        gradientClass: 'accent',
      ),
      GameModeConfig(
        title: 'Practice Mode',
        description: 'Perfect your hand cricket skills',
        icon: '🎯',
        difficulty: 'Custom',
        players: 'Solo',
        timeEstimate: 'Unlimited',
        gradientClass: 'secondary',
      ),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Hero Section
              _buildHeroSection(),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 48),
                      
                      // Stats Card
                      _buildStatsCard().animate().slideY(
                        begin: 0.3,
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutBack,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Welcome Card
                      _buildWelcomeCard().animate(delay: 100.ms).slideY(
                        begin: 0.3,
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutBack,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Quick Play Section
                      _buildQuickPlaySection(quickPlayModes).animate(delay: 200.ms).slideY(
                        begin: 0.3,
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutBack,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Multiplayer Section
                      _buildMultiplayerSection().animate(delay: 300.ms).slideY(
                        begin: 0.3,
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutBack,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Feature Cards
                      _buildFeatureCards().animate(delay: 400.ms).slideY(
                        begin: 0.3,
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutBack,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // How to Play
                      _buildHowToPlayCard().animate(delay: 500.ms).slideY(
                        begin: 0.3,
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutBack,
                      ),
                      
                      const SizedBox(height: 100), // Bottom padding for navigation
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavigation(currentIndex: 0),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      height: 260,
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      child: Stack(
        children: [
          // Background pattern or image can be added here
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.1),
                  Colors.black.withOpacity(0.3),
                ],
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '🏏',
                  style: TextStyle(fontSize: 56),
                ).animate(onPlay: (controller) => controller.repeat())
                  .shimmer(duration: 3000.ms)
                  .animate(delay: 500.ms)
                  .scale(duration: 1000.ms, curve: Curves.elasticOut),
                
                const SizedBox(height: 16),
                
                Text(
                  'Wicket Whiz Kids',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    shadows: [
                      const Shadow(
                        offset: Offset(2, 2),
                        blurRadius: 4,
                        color: Colors.black26,
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(duration: 800.ms).slideX(),
                
                const SizedBox(height: 8),
                
                Text(
                  'The Ultimate Hand Cricket Game!',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white.withOpacity(0.95),
                    fontWeight: FontWeight.w600,
                    shadows: [
                      const Shadow(
                        offset: Offset(1, 1),
                        blurRadius: 2,
                        color: Colors.black26,
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ).animate(delay: 300.ms).fadeIn(duration: 800.ms),
                
                const SizedBox(height: 16),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildHeroBadge('⚡ Fast-Paced'),
                    const SizedBox(width: 12),
                    _buildHeroBadge('⭐ Kid-Friendly'),
                  ],
                ).animate(delay: 600.ms).fadeIn(duration: 800.ms).slideY(begin: 0.5),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildStatsCard() {
    return const StatsGrid(
      gamesPlayed: 156,
      gamesWon: 98,
      currentLevel: 12,
      winStreak: 8,
    );
  }

  Widget _buildWelcomeCard() {
    return GradientCard(
      gradient: AppTheme.primaryGradient,
      child: Column(
        children: [
          Text(
            'Welcome, Champion! 🎮',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Enter your name to start your cricket adventure',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _playerNameController,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: 'Your awesome name...',
              hintStyle: TextStyle(
                color: Colors.grey[400],
                fontWeight: FontWeight.w500,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickPlaySection(List<GameModeConfig> modes) {
    return Column(
      children: [
        Text(
          'Quick Play',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            foreground: Paint()
              ..shader = AppTheme.primaryGradient.createShader(
                const Rect.fromLTWH(0, 0, 200, 70),
              ),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Choose your game mode',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Colors.grey[600],
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        ...modes.asMap().entries.map((entry) {
          final index = entry.key;
          final mode = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GameModeCard(
              mode: mode,
              onTap: () => _handleQuickPlay(mode),
            ).animate(delay: (index * 100).ms)
              .slideX(begin: 0.3, curve: Curves.easeOutBack),
          );
        }),
      ],
    );
  }

  Widget _buildMultiplayerSection() {
    return GradientCard(
      gradient: AppTheme.secondaryGradient,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.group,
                color: Colors.white,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                'Play with Friends',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white.withOpacity(0.7),
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
              tabs: const [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_circle_outline, size: 20),
                      SizedBox(width: 8),
                      Text('Create'),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.login, size: 20),
                      SizedBox(width: 8),
                      Text('Join'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: TabBarView(
              controller: _tabController,
              children: [
                // Create Tab
                Column(
                  children: [
                    ElevatedButton(
                      onPressed: _playerNameController.text.trim().isEmpty ? null : _handleCreateRoom,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.secondary,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.group_add, size: 24),
                          SizedBox(width: 12),
                          Text(
                            'Create New Room',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // Join Tab
                Column(
                  children: [
                    TextField(
                      controller: _roomCodeController,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                      decoration: InputDecoration(
                        hintText: 'ENTER CODE',
                        hintStyle: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          letterSpacing: 2,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.1),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (value) {
                        _roomCodeController.text = value.toUpperCase();
                        _roomCodeController.selection = TextSelection.fromPosition(
                          TextPosition(offset: _roomCodeController.text.length),
                        );
                      },
                      maxLength: 6,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: (_playerNameController.text.trim().isEmpty || _roomCodeController.text.trim().isEmpty) 
                        ? null 
                        : _handleJoinRoom,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.secondary,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.sports_esports, size: 24),
                          SizedBox(width: 12),
                          Text(
                            'Join Room',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCards() {
    return Row(
      children: [
        Expanded(
          child: _buildFeatureCard(
            title: 'Tournaments',
            subtitle: 'Compete & Win',
            icon: Icons.emoji_events,
            color: AppTheme.warning,
            badge: '3 Active',
            onTap: () => context.push('/tournament'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildFeatureCard(
            title: 'Achievements',
            subtitle: 'Unlock Rewards',
            icon: Icons.military_tech,
            color: AppTheme.player1,
            badge: '12/20',
            onTap: () => context.push('/achievements'),
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                color: color,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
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
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: color.withOpacity(0.3),
                ),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate(onPlay: (controller) => controller.forward())
      .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOut);
  }

  Widget _buildHowToPlayCard() {
    return GradientCard(
      gradient: AppTheme.secondaryGradient,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.help_outline,
                color: Colors.white,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'How to Play',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...[
            ('🖐️', 'Choose fingers (0-5) to make your play'),
            ('⚡', 'Reveal simultaneously with opponent'),
            ('❌', 'Same number = FOUL! Round ends'),
            ('🏃', 'Different numbers = Add for runs!'),
            ('🏆', 'First to target score wins!'),
          ].map((rule) => _buildRuleItem(rule.$1, rule.$2)),
        ],
      ),
    );
  }

  Widget _buildRuleItem(String emoji, String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}