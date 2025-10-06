import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class StreakCounter extends StatelessWidget {
  final int streak;

  const StreakCounter({
    super.key,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    if (streak <= 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            Colors.orange.withOpacity(0.9),
            Colors.deepOrange.withOpacity(0.9),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.4),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '🔥',
            style: TextStyle(fontSize: 20),
          )
            .animate(onPlay: (controller) => controller.repeat())
            .scale(
              begin: const Offset(1.0, 1.0),
              end: const Offset(1.3, 1.3),
              duration: const Duration(milliseconds: 500),
            )
            .then()
            .scale(
              begin: const Offset(1.3, 1.3),
              end: const Offset(1.0, 1.0),
              duration: const Duration(milliseconds: 500),
            ),
          
          const SizedBox(width: 8),
          
          Text(
            '$streak',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: Colors.black54,
                  offset: Offset(1, 1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 4),
          
          const Text(
            'STREAK',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 1,
              shadows: [
                Shadow(
                  color: Colors.black54,
                  offset: Offset(1, 1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    )
      .animate()
      .scale(
        begin: const Offset(0.8, 0.8),
        duration: const Duration(milliseconds: 200),
        curve: Curves.bounceOut,
      )
      .fadeIn(duration: const Duration(milliseconds: 200));
  }
}