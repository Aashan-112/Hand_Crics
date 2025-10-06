import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:animated_digit/animated_digit.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/game_provider.dart';
import '../constants/design_system.dart';
import '../config/theme.dart';

class Scoreboard extends StatefulWidget {
  final Player player1;
  final Player player2;
  final int targetScore;

  const Scoreboard({
    super.key,
    required this.player1,
    required this.player2,
    required this.targetScore,
  });

  @override
  State<Scoreboard> createState() => _ScoreboardState();
}

class _ScoreboardState extends State<Scoreboard>
    with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _pulseController;
  int _previousPlayer1Score = 0;
  int _previousPlayer2Score = 0;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _previousPlayer1Score = widget.player1.score;
    _previousPlayer2Score = widget.player2.score;
  }

  @override
  void didUpdateWidget(Scoreboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Trigger pulse animation on score change
    if (widget.player1.score != _previousPlayer1Score ||
        widget.player2.score != _previousPlayer2Score) {
      _pulseController.forward().then((_) {
        _pulseController.reverse();
      });
    }
    
    _previousPlayer1Score = widget.player1.score;
    _previousPlayer2Score = widget.player2.score;
  }

  @override
  void dispose() {
    _glowController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < DesignSystem.mobileBreakpoint;
    
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Container(
          padding: EdgeInsets.all(
            (isSmallScreen ? DesignSystem.spacingMD : DesignSystem.spacingLG) +
            (_pulseController.value * 2)
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.25 + (_glowController.value * 0.05)),
                Colors.white.withOpacity(0.15 + (_glowController.value * 0.05)),
                AppTheme.primaryBlue.withOpacity(0.05 * _glowController.value),
              ],
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.3 + (_glowController.value * 0.1)),
              width: 1.5 + (_pulseController.value * 0.5),
            ),
            boxShadow: [
              ...DesignSystem.shadowLG,
              BoxShadow(
                color: AppTheme.primaryBlue.withOpacity(0.1 * _glowController.value),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildPlayerScore(
                  widget.player1.name, 
                  widget.player1.score, 
                  widget.targetScore, 
                  isSmallScreen
                ),
              ),
              // Enhanced VS section with animations
              Container(
                margin: EdgeInsets.symmetric(horizontal: DesignSystem.spacingMD),
                child: Column(
                  children: [
                    // Animated VS badge
                    Shimmer.fromColors(
                      baseColor: Colors.white.withOpacity(0.9),
                      highlightColor: AppTheme.primaryBlue.withOpacity(0.8),
                      period: const Duration(milliseconds: 2000),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: DesignSystem.spacingSM + (_pulseController.value * 2),
                          vertical: DesignSystem.spacingXS + (_pulseController.value * 1),
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryBlue.withOpacity(0.2),
                              AppTheme.hotPink.withOpacity(0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(DesignSystem.radiusSM),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.4 + (_glowController.value * 0.2)),
                            width: 1 + (_pulseController.value * 0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryBlue.withOpacity(0.3 * _glowController.value),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Text(
                          'VS',
                          style: DesignSystem.captionMD.copyWith(
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.w900,
                            fontSize: (isSmallScreen ? 10 : 12) + (_pulseController.value * 1),
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    )
                        .animate(onPlay: (controller) => controller.repeat())
                        .shimmer(
                          duration: 2000.ms,
                          color: Colors.white.withOpacity(0.3),
                        ),
                    
                    SizedBox(height: DesignSystem.spacingXS),
                    
                    // Animated divider with gradient
                    Container(
                      height: isSmallScreen ? 40 : 50,
                      width: 2 + (_pulseController.value * 1),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppTheme.primaryBlue.withOpacity(0.6 + (_glowController.value * 0.2)),
                            Colors.white.withOpacity(0.5 + (_glowController.value * 0.2)),
                            AppTheme.hotPink.withOpacity(0.4 + (_glowController.value * 0.2)),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.3 * _glowController.value),
                            blurRadius: 4,
                            spreadRadius: 0.5,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _buildPlayerScore(
                  widget.player2.name, 
                  widget.player2.score, 
                  widget.targetScore, 
                  isSmallScreen
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlayerScore(String name, int score, int target, bool isSmallScreen) {
    final progress = (score / target).clamp(0.0, 1.0);
    final isWinning = score > 0 && score >= target;
    final isLeading = score > 0;

    return Column(
      children: [
        // Player name with status indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isWinning)
              Container(
                margin: EdgeInsets.only(right: DesignSystem.spacingXS),
                child: Icon(
                  Icons.emoji_events_rounded,
                  size: isSmallScreen ? 14 : 16,
                  color: Colors.amber,
                ),
              ),
            Flexible(
              child: Text(
                name,
                style: DesignSystem.bodyMD.copyWith(
                  fontSize: isSmallScreen ? 12 : 14,
                  fontWeight: FontWeight.w600,
                  color: isWinning 
                      ? Colors.amber
                      : isLeading 
                          ? Colors.white.withOpacity(0.9)
                          : Colors.white.withOpacity(0.7),
                ),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        SizedBox(height: DesignSystem.spacingSM),
        
        // Score display
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: DesignSystem.spacingSM,
            vertical: DesignSystem.spacingXS,
          ),
          decoration: BoxDecoration(
            color: isWinning 
                ? Colors.amber.withOpacity(0.1)
                : Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(DesignSystem.radiusMD),
            border: Border.all(
              color: isWinning 
                  ? Colors.amber.withOpacity(0.3)
                  : Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              // Animated score display
              AnimatedDigitWidget(
                value: score,
                textStyle: DesignSystem.displaySM.copyWith(
                  fontSize: (isSmallScreen ? 24 : 28) + (_pulseController.value * 2),
                  fontWeight: FontWeight.w900,
                  color: isWinning ? Colors.amber : Colors.white,
                  shadows: isWinning 
                      ? [
                          Shadow(
                            color: Colors.amber.withOpacity(0.6),
                            blurRadius: 4 + (_pulseController.value * 2),
                          ),
                        ]
                      : [
                          Shadow(
                            color: Colors.white.withOpacity(0.3),
                            blurRadius: 2 + (_pulseController.value * 1),
                          ),
                        ],
                ),
                duration: const Duration(milliseconds: 800),
                curve: Curves.elasticOut,
                enableSeparator: false,
              ),
              Text(
                '/ $target',
                style: DesignSystem.captionMD.copyWith(
                  fontSize: isSmallScreen ? 10 : 12,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
        
        SizedBox(height: DesignSystem.spacingSM),
        
        // Enhanced animated progress bar
        Container(
          width: double.infinity,
          height: (isSmallScreen ? 6 : 8) + (_pulseController.value * 1),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: Colors.white.withOpacity(0.15),
            border: Border.all(
              color: Colors.white.withOpacity(0.1 + (_glowController.value * 0.1)),
              width: 0.5 + (_pulseController.value * 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: (isWinning ? Colors.amber : AppTheme.primaryBlue)
                    .withOpacity(0.3 * _glowController.value),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                // Base progress bar
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isWinning 
                        ? Colors.amber.withOpacity(0.8)
                        : progress > 0.7 
                            ? AppTheme.vibrantOrange.withOpacity(0.8)
                            : progress > 0.3 
                                ? AppTheme.primaryBlue.withOpacity(0.8)
                                : AppTheme.primaryBlue.withOpacity(0.6),
                  ),
                ),
                
                // Animated shimmer overlay
                if (progress > 0)
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _glowController,
                      builder: (context, child) {
                        return Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            gradient: LinearGradient(
                              begin: Alignment(-1 + (_glowController.value * 2), 0),
                              end: Alignment(1 + (_glowController.value * 2), 0),
                              colors: [
                                Colors.transparent,
                                Colors.white.withOpacity(0.3),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.5, 1.0],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        )
            .animate(
              target: progress > 0 ? 1.0 : 0.0,
            )
            .scaleXY(
              begin: 0.8,
              end: 1.0,
              duration: 400.ms,
            )
            .fadeIn(duration: 300.ms),
        
        // Progress percentage
        if (progress > 0)
          Padding(
            padding: EdgeInsets.only(top: DesignSystem.spacingXS),
            child: Text(
              '${(progress * 100).toInt()}%',
              style: DesignSystem.captionSM.copyWith(
                color: Colors.white.withOpacity(0.5),
                fontSize: isSmallScreen ? 8 : 10,
              ),
            ),
          ),
      ],
    );
  }
}