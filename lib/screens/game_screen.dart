import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/theme.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/achievement_provider.dart';
import '../models/achievement.dart';
import '../widgets/animated_background.dart';
import '../widgets/hand_selector.dart';
import '../widgets/hand_display.dart';
import '../widgets/scoreboard.dart';
import '../widgets/game_result.dart';
import '../widgets/tutorial_dialog.dart';
import '../widgets/achievement_popup.dart';
import '../widgets/streak_counter.dart';
import '../widgets/runs_popup.dart';
import '../widgets/particle_effect_painter.dart';

class GameScreen extends StatefulWidget {
  final String mode;
  final String playerName;
  final String difficulty;
  
  const GameScreen({
    super.key,
    required this.mode,
    required this.playerName,
    required this.difficulty,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _phaseTransitionController;
  late AnimationController _backgroundController;
  Achievement? _currentAchievement;
  GamePhase? _previousPhase;
  bool _autoTurnScheduled = false;
  bool? _lastBatterIsPlayer1;
  OverlayEntry? _turnToastEntry;
  Timer? _turnToastTimer;
  
  @override
  void initState() {
    super.initState();
    print('GameScreen: initState called');
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _phaseTransitionController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _backgroundController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat();
    print('GameScreen: Controllers initialized');
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('GameScreen: addPostFrameCallback triggered');
      try {
        final gameProvider = Provider.of<GameProvider>(context, listen: false);
        final achievementProvider = Provider.of<AchievementProvider>(context, listen: false);
        
        print('GameScreen: Retrieved providers successfully');
        print('GameScreen: playerName=${widget.playerName}');
        
        // Connect achievement provider to game provider
        gameProvider.setAchievementProvider(achievementProvider);
        print('GameScreen: About to initialize game');
        gameProvider.initializeGame(widget.playerName, 'Computer', difficulty: _parseDifficulty(widget.difficulty));
        print('GameScreen: Game initialization completed');
        
        final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
        if (!settingsProvider.hasSeenTutorial) {
          _showTutorial();
        }
      } catch (e) {
        print('GameScreen: ERROR during initialization: $e');
      }
    });
  }
  
  @override
  void dispose() {
    _turnToastTimer?.cancel();
    _turnToastEntry?.remove();
    _turnToastEntry = null;
    _confettiController.dispose();
    _phaseTransitionController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }
  
  void _handlePhaseChange(GamePhase newPhase) {
    if (_previousPhase != newPhase) {
      _phaseTransitionController.forward().then((_) {
        _phaseTransitionController.reverse();
      });
      _previousPhase = newPhase;
      if (newPhase == GamePhase.finished) {
        _confettiController.play();
      }
      if (newPhase == GamePhase.selecting) {
        _autoTurnScheduled = false; // reset when a new selection phase begins
        // Show turn toast when batter alternates (but skip on first time)
        final isP1Batting = Provider.of<GameProvider>(context, listen: false).isPlayer1Batting;
        if (_lastBatterIsPlayer1 != null && _lastBatterIsPlayer1 != isP1Batting) {
          _showTurnToast(isP1Batting);
        }
        _lastBatterIsPlayer1 = isP1Batting;
      }
    }
  }
  
  void _showTutorial() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => TutorialDialog(
        onComplete: () {
          Provider.of<SettingsProvider>(context, listen: false)
              .setHasSeenTutorial(true);
          Navigator.of(context).pop();
        },
      ),
    );
  }
  
  void _checkAchievements(int? runs, int streak) {
    final achievementProvider = Provider.of<AchievementProvider>(context, listen: false);
    
    Achievement? newAchievement;
    
    if (runs == 4) {
      newAchievement = achievementProvider.getAchievement(AchievementType.boundary4);
      _triggerSpecialConfetti('boundary');
    } else if (runs != null && runs >= 6) {
      newAchievement = achievementProvider.getAchievement(AchievementType.boundary6);
      _triggerSpecialConfetti('six');
    } else if (runs != null && runs >= 8) {
      _triggerSpecialConfetti('mega');
    } else if (streak >= 3) {
      newAchievement = achievementProvider.getAchievement(AchievementType.streak3);
      _triggerSpecialConfetti('streak');
    } else if (runs != null && runs > 0) {
      _triggerSpecialConfetti('normal');
    }
    
    if (newAchievement != null && newAchievement.isUnlocked) {
      // Defer setState to avoid calling it during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _currentAchievement = newAchievement);
      });
    }
  }
  
  void _triggerSpecialConfetti(String type) {
    // Stop any current confetti
    _confettiController.stop();
    
    // Configure confetti based on achievement type
    switch (type) {
      case 'boundary':
        _confettiController.play();
        break;
      case 'six':
        _confettiController.play();
        // Add extra celebration
        Future.delayed(const Duration(milliseconds: 500), () {
          _confettiController.play();
        });
        break;
      case 'mega':
        // Triple confetti burst for mega scores
        _confettiController.play();
        Future.delayed(const Duration(milliseconds: 300), () {
          _confettiController.play();
        });
        Future.delayed(const Duration(milliseconds: 600), () {
          _confettiController.play();
        });
        break;
      case 'streak':
        _confettiController.play();
        break;
      case 'normal':
        // Light celebration for normal runs
        _confettiController.play();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        print('GameScreen: Consumer build called');
        print('GameScreen: Game phase = ${gameProvider.gamePhase}');
        print('GameScreen: Player1 = ${gameProvider.player1?.name}, Player2 = ${gameProvider.player2?.name}');
        print('GameScreen: Player1 selectedNumber = ${gameProvider.player1?.selectedNumber}');

        // Ensure auto computer turn gets scheduled on every fresh selecting phase
        if (gameProvider.gamePhase == GamePhase.selecting && _previousPhase != GamePhase.selecting) {
          _previousPhase = GamePhase.selecting;
          _autoTurnScheduled = false;
        }
        
        if (gameProvider.gamePhase == GamePhase.finished) {
          return _buildGameFinished(gameProvider);
        }
        
        // Check for achievements
        if (gameProvider.gamePhase == GamePhase.result) {
          _checkAchievements(gameProvider.lastRuns, gameProvider.streak);
        }
        
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (!didPop) {
              _showExitConfirmation(context);
            }
          },
          child: Scaffold(
            body: Stack(
              children: [
                const AnimatedBackground(),
                SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(MediaQuery.of(context).size.width < 360 ? 12 : 20),
                  child: Column(
                    children: [
                      _buildHeader(gameProvider),
                      SizedBox(height: MediaQuery.of(context).size.width < 360 ? 16 : 24),
                      if (gameProvider.player1 != null && gameProvider.player2 != null)
                        Scoreboard(
                          player1: gameProvider.player1!,
                          player2: gameProvider.player2!,
                          targetScore: gameProvider.targetScore,
                        )
                      else
                        const Center(
                          child: CircularProgressIndicator(),
                        ),
                      SizedBox(height: MediaQuery.of(context).size.width < 360 ? 16 : 24),
                      _buildGameCard(gameProvider),
                      SizedBox(height: MediaQuery.of(context).size.width < 360 ? 12 : 16),
                      Text(
                        'Target: ${gameProvider.targetScore} runs • Current Round',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                ),
              // Enhanced Multi-layer Confetti System
              // Main confetti explosion from top
              Align(
                alignment: Alignment.topCenter,
                child: IgnorePointer(
                  ignoring: true,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirectionality: BlastDirectionality.explosive,
                    particleDrag: 0.05,
                    emissionFrequency: 0.03,
                    numberOfParticles: 80,
                    gravity: 0.08,
                    colors: const [
                      AppTheme.primaryBlue,
                      AppTheme.hotPink,
                      AppTheme.sunshineYellow,
                      AppTheme.grassGreen,
                      AppTheme.vibrantOrange,
                      Colors.purple,
                      Colors.cyan,
                    ],
                    createParticlePath: _createCustomParticlePath,
                  ),
                ),
              ),
              
              // Left side confetti shower
              Positioned(
                left: 0,
                top: MediaQuery.of(context).size.height * 0.2,
                child: IgnorePointer(
                  ignoring: true,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirection: 0, // Right direction
                    particleDrag: 0.02,
                    emissionFrequency: 0.02,
                    numberOfParticles: 30,
                    gravity: 0.05,
                    colors: const [
                      AppTheme.primaryBlue,
                      AppTheme.hotPink,
                      Colors.white,
                    ],
                  ),
                ),
              ),
              
              // Right side confetti shower  
              Positioned(
                right: 0,
                top: MediaQuery.of(context).size.height * 0.2,
                child: IgnorePointer(
                  ignoring: true,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirection: pi, // Left direction
                    particleDrag: 0.02,
                    emissionFrequency: 0.02,
                    numberOfParticles: 30,
                    gravity: 0.05,
                    colors: const [
                      AppTheme.sunshineYellow,
                      AppTheme.grassGreen,
                      Colors.white,
                    ],
                  ),
                ),
              ),
              
              // Floating particles background effect
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: true,
                  child: AnimatedBuilder(
                    animation: _backgroundController,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: ParticleEffectPainter(
                          animation: _backgroundController,
                          particleCount: 20,
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Streak Counter
              if (gameProvider.streak > 0)
                Positioned(
                  top: 100,
                  right: 20,
                  child: StreakCounter(streak: gameProvider.streak),
                ),
              // Achievement Popup
              if (_currentAchievement != null)
                AchievementPopup(
                  achievement: _currentAchievement!,
                  onComplete: () => setState(() => _currentAchievement = null),
                ),
              // Runs Popup
              if (gameProvider.gamePhase == GamePhase.result && 
                  !gameProvider.isFoul && 
                  gameProvider.lastRuns != null)
                RunsPopup(runs: gameProvider.lastRuns!),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildHeader(GameProvider gameProvider) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 16 : 20,
        vertical: isSmallScreen ? 12 : 16,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.9),
            Colors.white.withOpacity(0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.8),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Modern back button
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  // Show confirmation dialog before leaving
                  _showExitConfirmation(context);
                },
                child: Container(
                  padding: EdgeInsets.all(isSmallScreen ? 10 : 12),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: isSmallScreen ? 20 : 24,
                  ),
                ),
              ),
            ),
          ),
          
          // Game title and info
          Expanded(
            child: Column(
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                  child: Text(
                    'Hand Cricket',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 20 : 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.primaryBlue.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    '${_formatGameMode(widget.mode)} Mode',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 11 : 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Modern reset button
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.vibrantOrange, AppTheme.sunshineYellow],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.vibrantOrange.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  // Show reset confirmation
                  _showResetConfirmation(context, gameProvider);
                },
                child: Container(
                  padding: EdgeInsets.all(isSmallScreen ? 10 : 12),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: Colors.white,
                    size: isSmallScreen ? 20 : 24,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildGameCard(GameProvider gameProvider) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isSmallScreen ? 12 : 16),
      padding: EdgeInsets.all(isSmallScreen ? 20 : 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.grey[50]!,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: AppTheme.primaryBlue.withOpacity(0.05),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.8),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Modern phase title with animated background
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isSmallScreen ? 16 : 20,
              vertical: isSmallScreen ? 12 : 16,
            ),
            decoration: BoxDecoration(
              gradient: _getPhaseGradient(gameProvider.gamePhase),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _getPhaseColor(gameProvider.gamePhase).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _getPhaseEmoji(gameProvider.gamePhase),
                      style: TextStyle(fontSize: isSmallScreen ? 20 : 24),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _getPhaseTitle(gameProvider.gamePhase),
                      style: TextStyle(
                        fontSize: isSmallScreen ? 18 : 22,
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
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Batting indicator
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white.withOpacity(0.25)),
                  ),
                  child: Text(
                    gameProvider.isPlayer1Batting ? 'Batting: Player (YOU)' : 'Batting: Computer',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.95),
                      fontWeight: FontWeight.w700,
                      fontSize: isSmallScreen ? 11 : 12,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 28),
          
          // Game content based on phase
          gameProvider.gamePhase == GamePhase.selecting
            ? (
                gameProvider.isPlayer1Batting
                  ? HandSelector(
                      selectedNumber: gameProvider.player1?.selectedNumber,
                      isEnabled: gameProvider.gamePhase == GamePhase.selecting,
                      onSelect: (number) {
                        print('GameScreen: HandSelector onSelect callback triggered with number=$number');
                        gameProvider.selectNumber(number, isComputer: false);
                      },
                    )
                  : Builder(
                      builder: (context) {
                        if (!_autoTurnScheduled) {
                          _autoTurnScheduled = true;
                          // Delay slightly so the center toast is visible before auto-playing the computer turn
                          Future.delayed(const Duration(milliseconds: 650), () {
                            if (!mounted) return;
                            final gp = Provider.of<GameProvider>(context, listen: false);
                            if (gp.gamePhase == GamePhase.selecting && !gp.isPlayer1Batting) {
                              gp.autoComputerTurn();
                            }
                          });
                        }
                        return const SizedBox.shrink();
                      },
                    )
              )
            : AnimatedBuilder(
                animation: _phaseTransitionController,
                builder: (context, child) {
                  print('GameScreen: AnimatedBuilder build called, phase=${gameProvider.gamePhase}');
                  // Handle phase change
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _handlePhaseChange(gameProvider.gamePhase);
                  });
                  
                  if (gameProvider.gamePhase == GamePhase.revealing || 
                     gameProvider.gamePhase == GamePhase.result) {
                    return Column(
                  children: [
                    if (gameProvider.gamePhase == GamePhase.revealing && (gameProvider.player2?.selectedNumber == null))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Computer is thinking...'
                            ).animate()
                             .shimmer(duration: 1200.ms, color: Colors.white.withOpacity(0.4)),
                          ],
                        ),
                      ),
                    _buildHandsDisplay(gameProvider)
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .scaleXY(
                          begin: 0.9,
                          end: 1.0,
                          duration: 500.ms,
                          curve: Curves.easeOut,
                        ),
                    
                    if (gameProvider.gamePhase == GamePhase.result) ...[
                      const SizedBox(height: 24),
                      _buildResult(gameProvider)
                          .animate(delay: 200.ms)
                          .slideY(
                            begin: 0.3,
                            end: 0,
                            duration: 600.ms,
                            curve: Curves.elasticOut,
                          )
                          .fadeIn(duration: 400.ms),
                      const SizedBox(height: 28),
                    ],
                  ],
                );
              }
              
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
  
  void _showTurnToast(bool toPlayer1) {
    final text = toPlayer1 ? 'Over to Player (YOU)' : 'Over to Computer';
    // Clear any existing toast
    _turnToastTimer?.cancel();
    _turnToastEntry?.remove();
    _turnToastEntry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: IgnorePointer(
          ignoring: true,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 6)),
                ],
              ),
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            )
            .animate()
            .fadeIn(duration: 200.ms, curve: Curves.easeOut)
            .scaleXY(begin: 0.9, end: 1.0, duration: 200.ms, curve: Curves.easeOut)
            .then(delay: 500.ms)
            .fadeOut(duration: 200.ms, curve: Curves.easeIn),
          ),
        ),
      ),
    );
    Overlay.of(context, rootOverlay: true)?.insert(_turnToastEntry!);
    _turnToastTimer = Timer(const Duration(milliseconds: 950), () {
      _turnToastEntry?.remove();
      _turnToastEntry = null;
    });
  }
  
  String _getPhaseTitle(GamePhase phase) {
    switch (phase) {
      case GamePhase.selecting:
        return 'Choose Your Number!';
      case GamePhase.revealing:
        return 'Revealing Hands...';
      case GamePhase.result:
        return 'Round Result';
      case GamePhase.finished:
        return 'Game Over!';
    }
  }
  
  String _getPhaseEmoji(GamePhase phase) {
    switch (phase) {
      case GamePhase.selecting:
        return '🎯';
      case GamePhase.revealing:
        return '🔄';
      case GamePhase.result:
        return '📊';
      case GamePhase.finished:
        return '🏆';
    }
  }
  
  Gradient _getPhaseGradient(GamePhase phase) {
    switch (phase) {
      case GamePhase.selecting:
        return AppTheme.primaryGradient;
      case GamePhase.revealing:
        return LinearGradient(
          colors: [AppTheme.vibrantOrange, AppTheme.sunshineYellow],
        );
      case GamePhase.result:
        return AppTheme.successGradient;
      case GamePhase.finished:
        return LinearGradient(
          colors: [AppTheme.hotPink, AppTheme.primaryBlue],
        );
    }
  }
  
  Color _getPhaseColor(GamePhase phase) {
    switch (phase) {
      case GamePhase.selecting:
        return AppTheme.primaryBlue;
      case GamePhase.revealing:
        return AppTheme.vibrantOrange;
      case GamePhase.result:
        return AppTheme.grassGreen;
      case GamePhase.finished:
        return AppTheme.hotPink;
    }
  }
  
  Widget _buildHandsDisplay(GameProvider gameProvider) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;
    return Padding(
      padding: EdgeInsets.only(bottom: isSmallScreen ? 20 : 28),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Text(
                  gameProvider.player1?.name ?? 'Player 1',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 12),
                HandDisplay(
                  number: gameProvider.player1?.selectedNumber,
                  isRevealed: gameProvider.gamePhase == GamePhase.result,
                  playerColor: AppTheme.player1Color,
                ),
              ],
            ),
          ),
          SizedBox(width: isSmallScreen ? 16 : 24),
          Expanded(
            child: Column(
              children: [
                Text(
                  gameProvider.player2?.name ?? 'Player 2',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 12),
                HandDisplay(
                  number: gameProvider.player2?.selectedNumber,
                  isRevealed: gameProvider.gamePhase == GamePhase.result,
                  playerColor: AppTheme.player2Color,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildResult(GameProvider gameProvider) {
    if (gameProvider.isFoul) {
      return Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.errorColor.withOpacity(0.15),
              AppTheme.errorColor.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.errorColor.withOpacity(0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.errorColor.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            // Animated foul icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.errorColor.withOpacity(0.3),
                  width: 3,
                ),
              ),
              child: const Text('❌', style: TextStyle(fontSize: 48)),
            ),
            const SizedBox(height: 20),
            // Foul title with gradient text
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [AppTheme.errorColor, Colors.red[700]!],
              ).createShader(bounds),
              child: const Text(
                'FOUL!',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Both players chose the same number',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'No runs scored this round!',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.errorColor,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      final runs = gameProvider.lastRuns ?? 0;
      final isBonus = runs >= 8;
      final isBoundary = runs == 4 || runs == 6;
      
      return Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isBonus
                ? [AppTheme.hotPink.withOpacity(0.15), AppTheme.sunshineYellow.withOpacity(0.1)]
                : isBoundary
                    ? [AppTheme.primaryBlue.withOpacity(0.15), AppTheme.grassGreen.withOpacity(0.1)]
                    : [AppTheme.successColor.withOpacity(0.15), AppTheme.grassGreen.withOpacity(0.05)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: (isBonus ? AppTheme.hotPink : isBoundary ? AppTheme.primaryBlue : AppTheme.successColor).withOpacity(0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isBonus ? AppTheme.hotPink : isBoundary ? AppTheme.primaryBlue : AppTheme.successColor).withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            // Animated runs display
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: isBonus
                    ? LinearGradient(colors: [AppTheme.hotPink, AppTheme.sunshineYellow])
                    : isBoundary
                        ? AppTheme.primaryGradient
                        : AppTheme.successGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (isBonus ? AppTheme.hotPink : isBoundary ? AppTheme.primaryBlue : AppTheme.successColor).withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Text(
                isBonus ? '🔥' : isBoundary ? '🏆' : '🏃‍♂️',
                style: const TextStyle(fontSize: 48),
              ),
            ),
            const SizedBox(height: 20),
            // Runs score with special effects
            ShaderMask(
              shaderCallback: (bounds) => (isBonus
                  ? LinearGradient(colors: [AppTheme.hotPink, AppTheme.sunshineYellow])
                  : isBoundary
                      ? AppTheme.primaryGradient
                      : AppTheme.successGradient)
                  .createShader(bounds),
              child: Text(
                '+$runs Runs!',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Player name and achievement
            Text(
              '${gameProvider.player1!.name} scored $runs runs',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            if (isBonus || isBoundary) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: isBonus
                      ? LinearGradient(colors: [AppTheme.hotPink.withOpacity(0.2), AppTheme.sunshineYellow.withOpacity(0.1)])
                      : LinearGradient(
                          colors: [AppTheme.primaryBlue.withOpacity(0.2), AppTheme.grassGreen.withOpacity(0.1)],
                        ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isBonus ? '🔥 MEGA SCORE!' : isBoundary ? '🏆 BOUNDARY!' : '',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isBonus ? AppTheme.hotPink : AppTheme.primaryBlue,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }
  }
  
  Widget _buildGameFinished(GameProvider gameProvider) {
    final winnerLabel = gameProvider.player1!.score >= gameProvider.targetScore
        ? 'Player (YOU)'
        : gameProvider.player2!.name;
    return Scaffold(
      body: Stack(
        children: [
          const AnimatedBackground(),
          Align(
            alignment: Alignment.topCenter,
            child: IgnorePointer(
              ignoring: true,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: 0.05,
                numberOfParticles: 150,
                gravity: 0.08,
                colors: const [
                  AppTheme.primaryBlue,
                  AppTheme.hotPink,
                  AppTheme.sunshineYellow,
                  AppTheme.grassGreen,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: GameResult(
                winner: winnerLabel,
                finalScore: gameProvider.player1!.score,
                targetScore: gameProvider.targetScore,
                onPlayAgain: () => gameProvider.resetGame(),
                onBackToMenu: () => context.go('/'),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  GameDifficulty _parseDifficulty(String d) {
    switch (d.toLowerCase()) {
      case 'easy':
        return GameDifficulty.easy;
      case 'expert':
        return GameDifficulty.expert;
      case 'normal':
      case 'medium':
        return GameDifficulty.normal;
      default:
        return GameDifficulty.normal;
    }
  }
  
  String _formatGameMode(String mode) {
    switch (mode.toLowerCase()) {
      case 'quick':
        return 'Quick Play';
      case 'championship':
        return 'Championship';
      case 'practice':
        return 'Practice';
      default:
        return mode.split('').first.toUpperCase() + mode.substring(1);
    }
  }
  
  void _showExitConfirmation(BuildContext context) {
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
                    gradient: LinearGradient(
                      colors: [AppTheme.vibrantOrange, AppTheme.sunshineYellow],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.vibrantOrange.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.exit_to_app,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Exit Game?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Your current game progress will be lost. Are you sure you want to exit?',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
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
                          'Stay',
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
                          context.go('/');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.vibrantOrange,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Exit',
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
  
  void _showResetConfirmation(BuildContext context, GameProvider gameProvider) {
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
                    gradient: LinearGradient(
                      colors: [AppTheme.sunshineYellow, AppTheme.vibrantOrange],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.sunshineYellow.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.refresh,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Reset Game?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'This will restart the game with fresh scores. Current progress will be lost.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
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
                          'Cancel',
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
                          gameProvider.resetGame();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.sunshineYellow,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Reset',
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
  
  Path _createCustomParticlePath(Size size) {
    final path = Path();
    
    // Create a simple particle path
    path.addOval(Rect.fromCircle(center: Offset(size.width / 2, size.height / 2), radius: 2));
    return path;
  }
}
