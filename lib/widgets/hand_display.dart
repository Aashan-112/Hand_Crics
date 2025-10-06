import 'package:flutter/material.dart';

class HandDisplay extends StatelessWidget {
  final int? number;
  final bool isRevealed;
  final Color playerColor;

  const HandDisplay({
    super.key,
    this.number,
    required this.isRevealed,
    required this.playerColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withOpacity(0.1),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Center(
        child: _buildPlayerHand(),
      ),
    );
  }

  Widget _buildPlayerHand() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            playerColor.withOpacity(0.3),
            playerColor.withOpacity(0.1),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
      ),
      child: Center(
        child: Text(
          (isRevealed && number != null) ? '$number' : '?',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}