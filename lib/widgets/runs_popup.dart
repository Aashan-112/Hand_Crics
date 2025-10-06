import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class RunsPopup extends StatefulWidget {
  final int runs;

  const RunsPopup({
    super.key,
    required this.runs,
  });

  @override
  State<RunsPopup> createState() => _RunsPopupState();
}

class _RunsPopupState extends State<RunsPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isVisible = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    // Show animation
    _controller.forward();

    // Auto hide after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _controller.reverse().then((_) {
          if (mounted) {
            setState(() => _isVisible = false);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: Center(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF10B981), // Emerald 500
                  Color(0xFF059669), // Emerald 600
                  Color(0xFF047857), // Emerald 700
                ],
              ),
              border: Border.all(color: Colors.white.withOpacity(0.3), width: 4),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF10B981).withOpacity(0.4),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
                const BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Runs number with wiggle animation
                Text(
                  '+${widget.runs}',
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black38,
                        offset: Offset(2, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                )
                  .animate(onPlay: (controller) => controller.repeat())
                  .rotate(
                    begin: -0.05,
                    end: 0.05,
                    duration: const Duration(milliseconds: 200),
                  )
                  .then()
                  .rotate(
                    begin: 0.05,
                    end: -0.05,
                    duration: const Duration(milliseconds: 200),
                  ),

                const SizedBox(height: 8),

                // "Runs!" text
                const Text(
                  'RUNS!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),

                const SizedBox(height: 8),

                // Cricket emoji with bounce
                const Text(
                  '🏏',
                  style: TextStyle(fontSize: 40),
                )
                  .animate(onPlay: (controller) => controller.repeat())
                  .moveY(
                    begin: 0,
                    end: -10,
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeInOut,
                  )
                  .then()
                  .moveY(
                    begin: -10,
                    end: 0,
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeInOut,
                  ),
              ],
            ),
          )
            .animate()
            .scale(
              begin: const Offset(0, 0),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
            )
            .fadeIn(
              duration: const Duration(milliseconds: 300),
            ),
        ),
      ),
    );
  }
}