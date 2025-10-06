import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/design_system.dart';

class GameModeCard extends StatelessWidget {
  final String title;
  final String description;
  final String emoji;
  final String difficulty;
  final String players;
  final String timeEstimate;
  final Gradient gradient;
  final VoidCallback onTap;

  const GameModeCard({
    super.key,
    required this.title,
    required this.description,
    required this.emoji,
    required this.difficulty,
    required this.players,
    required this.timeEstimate,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = DesignSystem.isSmallScreen(context);
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
            boxShadow: DesignSystem.shadowLG,
          ),
          child: Container(
            padding: EdgeInsets.all(isSmallScreen ? DesignSystem.spaceMD : DesignSystem.spaceLG),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: isSmallScreen ? 50 : 60,
                    height: isSmallScreen ? 50 : 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(DesignSystem.radiusMD),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        emoji,
                        style: TextStyle(fontSize: isSmallScreen ? 24 : 32),
                      ),
                    ),
                  ),
                  SizedBox(width: DesignSystem.spaceMD),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: DesignSystem.headlineMedium(context).copyWith(
                            color: Colors.white,
                            fontSize: isSmallScreen ? 20 : 24,
                          ),
                        ),
                        SizedBox(height: DesignSystem.spaceXS),
                        Text(
                          description,
                          style: DesignSystem.bodyMedium(context).copyWith(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: isSmallScreen ? 12 : 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Colors.white.withOpacity(0.8),
                    size: isSmallScreen ? 18 : 20,
                  ),
                ],
              ),
              SizedBox(height: DesignSystem.spacingLG),
              Wrap(
                spacing: DesignSystem.spacingSM,
                runSpacing: DesignSystem.spacingSM,
                children: [
                  _buildInfoChip(Icons.speed_rounded, difficulty, isSmallScreen),
                  _buildInfoChip(Icons.people_rounded, players, isSmallScreen),
                  _buildInfoChip(Icons.schedule_rounded, timeEstimate, isSmallScreen),
                ],
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? DesignSystem.spacingSM : DesignSystem.spacingMD,
        vertical: DesignSystem.spacingXS,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(DesignSystem.radiusSM),
        border: Border.all(
          color: Colors.white.withOpacity(0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: isSmallScreen ? 12 : 14,
            color: Colors.white.withOpacity(0.9),
          ),
          SizedBox(width: DesignSystem.spacingXS),
          Text(
            text,
            style: DesignSystem.captionMD.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: isSmallScreen ? 10 : 12,
            ),
          ),
        ],
      ),
    );
  }
}