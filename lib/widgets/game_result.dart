import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/design_system.dart';

class GameResult extends StatelessWidget {
  final String winner;
  final int finalScore;
  final int targetScore;
  final VoidCallback? onPlayAgain;
  final VoidCallback? onBackToMenu;

  const GameResult({
    super.key,
    required this.winner,
    required this.finalScore,
    required this.targetScore,
    this.onPlayAgain,
    this.onBackToMenu,
  });

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < DesignSystem.mobileBreakpoint;
    
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? DesignSystem.spacingLG : DesignSystem.spacingXL),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.25),
            Colors.white.withOpacity(0.15),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: DesignSystem.shadowXL,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '🎉',
            style: TextStyle(fontSize: isSmallScreen ? 48 : 60),
          ),
          SizedBox(height: DesignSystem.spacingMD),
          Text(
            'Game Over!',
            style: DesignSystem.headingLG.copyWith(
              color: Colors.white,
              fontSize: isSmallScreen ? 20 : 24,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: DesignSystem.spacingSM),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: DesignSystem.spacingMD,
              vertical: DesignSystem.spacingSM,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(DesignSystem.radiusMD),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Winner: $winner',
                  style: DesignSystem.bodyLG.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: isSmallScreen ? 16 : 18,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: DesignSystem.spacingXS),
                Text(
                  'Final Score: $finalScore / $targetScore',
                  style: DesignSystem.bodyMD.copyWith(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: isSmallScreen ? 14 : 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          SizedBox(height: DesignSystem.spacingXL),
          Row(
            children: [
              if (onPlayAgain != null)
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      onPlayAgain!();
                    },
                    style: DesignSystem.primaryButtonStyle.copyWith(
                      padding: MaterialStateProperty.all(
                        EdgeInsets.symmetric(
                          vertical: isSmallScreen ? DesignSystem.spacingSM : DesignSystem.spacingMD,
                        ),
                      ),
                      textStyle: MaterialStateProperty.all(
                        DesignSystem.bodyMD.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: isSmallScreen ? 14 : 16,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.refresh_rounded,
                          size: isSmallScreen ? 16 : 18,
                        ),
                        SizedBox(width: DesignSystem.spacingSM),
                        const Text('Play Again'),
                      ],
                    ),
                  ),
                ),
              if (onPlayAgain != null && onBackToMenu != null)
                SizedBox(width: DesignSystem.spacingSM),
              if (onBackToMenu != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      onBackToMenu!();
                    },
                    style: DesignSystem.secondaryButtonStyle.copyWith(
                      padding: MaterialStateProperty.all(
                        EdgeInsets.symmetric(
                          vertical: isSmallScreen ? DesignSystem.spacingSM : DesignSystem.spacingMD,
                        ),
                      ),
                      side: MaterialStateProperty.all(
                        BorderSide(
                          color: Colors.white.withOpacity(0.8),
                          width: 1.5,
                        ),
                      ),
                      textStyle: MaterialStateProperty.all(
                        DesignSystem.bodyMD.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: isSmallScreen ? 14 : 16,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.home_rounded,
                          size: isSmallScreen ? 16 : 18,
                        ),
                        SizedBox(width: DesignSystem.spacingSM),
                        const Text('Home'),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}