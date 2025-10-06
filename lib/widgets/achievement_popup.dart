import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/achievement.dart';

// Achievement definitions moved to achievement_provider.dart

class AchievementPopup extends StatefulWidget {
  final Achievement achievement;
  final VoidCallback onComplete;

  const AchievementPopup({
    super.key,
    required this.achievement,
    required this.onComplete,
  });

  @override
  State<AchievementPopup> createState() => _AchievementPopupState();
}

class _AchievementPopupState extends State<AchievementPopup> {
  bool _show = true;

  @override
  void initState() {
    super.initState();
    
    // Auto hide after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _show = false);
        Future.delayed(const Duration(milliseconds: 300), widget.onComplete);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();

    final achievement = widget.achievement;

    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.05),
                ],
              ),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
              boxShadow: [
                BoxShadow(
                  color: achievement.color.withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animated emoji
                Text(
                  achievement.emoji,
                  style: const TextStyle(fontSize: 80),
                )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scale(
                    begin: const Offset(1.0, 1.0),
                    end: const Offset(1.2, 1.2),
                    duration: const Duration(milliseconds: 500),
                  )
                  .then()
                  .scale(
                    begin: const Offset(1.2, 1.2),
                    end: const Offset(1.0, 1.0),
                    duration: const Duration(milliseconds: 500),
                  ),
                
                const SizedBox(height: 16),
                
                // Title
                Text(
                  achievement.title,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: achievement.color,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.3),
                        offset: const Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                )
                  .animate()
                  .fadeIn(duration: const Duration(milliseconds: 300))
                  .scale(
                    begin: const Offset(0.5, 0.5),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.bounceOut,
                  ),
                
                const SizedBox(height: 8),
                
                // Message
                Text(
                  achievement.description,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                )
                  .animate()
                  .fadeIn(
                    delay: const Duration(milliseconds: 200),
                    duration: const Duration(milliseconds: 400),
                  )
                  .slideY(
                    begin: 0.5,
                    end: 0,
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOut,
                  ),
              ],
            ),
          )
            .animate()
            .scale(
              begin: const Offset(0.3, 0.3),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
            )
            .rotate(
              begin: -0.1,
              end: 0,
              duration: const Duration(milliseconds: 600),
            ),
        ),
      ),
    );
  }
}