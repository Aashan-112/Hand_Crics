import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class TutorialStep {
  final String title;
  final String description;
  final String emoji;
  final String? tip;

  const TutorialStep({
    required this.title,
    required this.description,
    required this.emoji,
    this.tip,
  });
}

final List<TutorialStep> tutorialSteps = [
  const TutorialStep(
    title: 'Welcome to Hand Cricket!',
    description: 'Get ready for the most exciting cricket game ever! Let\'s learn how to play.',
    emoji: '🏏',
  ),
  const TutorialStep(
    title: 'Choose Your Number',
    description: 'Tap on any number from 0 to 5. This is your cricket shot!',
    emoji: '✋',
    tip: 'Pick wisely! Each number gives you different runs.',
  ),
  const TutorialStep(
    title: 'Score Runs',
    description: 'If you and your opponent pick different numbers, you score runs equal to the sum!',
    emoji: '🏃‍♂️',
    tip: 'Higher numbers = more runs!',
  ),
  const TutorialStep(
    title: 'Avoid Fouls',
    description: 'If both players pick the same number, it\'s a FOUL! No runs scored.',
    emoji: '❌',
    tip: 'Try to guess what your opponent will pick!',
  ),
  const TutorialStep(
    title: 'Reach the Target',
    description: 'First player to reach 25 runs wins! Ready to become a champion?',
    emoji: '🏆',
    tip: 'Let\'s play and have fun!',
  ),
];

class TutorialDialog extends StatefulWidget {
  final VoidCallback onComplete;

  const TutorialDialog({
    super.key,
    required this.onComplete,
  });

  @override
  State<TutorialDialog> createState() => _TutorialDialogState();
}

class _TutorialDialogState extends State<TutorialDialog> {
  int currentStep = 0;

  void _handleNext() {
    if (currentStep < tutorialSteps.length - 1) {
      setState(() => currentStep++);
    } else {
      widget.onComplete();
    }
  }

  void _handleSkip() {
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final step = tutorialSteps[currentStep];
    
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1E293B), // slate-800
              Color(0xFF0F172A), // slate-900
            ],
          ),
          border: Border.all(
            color: Colors.blue.withOpacity(0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 2,
            ),
            const BoxShadow(
              color: Colors.black54,
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated emoji
              Text(
                step.emoji,
                style: const TextStyle(fontSize: 80),
              )
                .animate(onPlay: (controller) => controller.repeat())
                .rotate(
                  begin: -0.1,
                  end: 0.1,
                  duration: const Duration(milliseconds: 600),
                )
                .then()
                .rotate(
                  begin: 0.1,
                  end: -0.1,
                  duration: const Duration(milliseconds: 600),
                )
                .scale(
                  begin: const Offset(1.0, 1.0),
                  end: const Offset(1.1, 1.1),
                  duration: const Duration(milliseconds: 600),
                )
                .then()
                .scale(
                  begin: const Offset(1.1, 1.1),
                  end: const Offset(1.0, 1.0),
                  duration: const Duration(milliseconds: 600),
                ),

              const SizedBox(height: 24),

              // Title
              Text(
                step.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              )
                .animate()
                .fadeIn(duration: const Duration(milliseconds: 400))
                .slideX(
                  begin: 0.3,
                  duration: const Duration(milliseconds: 400),
                ),

              const SizedBox(height: 16),

              // Description
              Text(
                step.description,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[300],
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              )
                .animate()
                .fadeIn(
                  delay: const Duration(milliseconds: 200),
                  duration: const Duration(milliseconds: 400),
                ),

              // Tip section
              if (step.tip != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.amber.withOpacity(0.1),
                    border: Border.all(
                      color: Colors.amber.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Text('💡', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.amber[200],
                            ),
                            children: [
                              const TextSpan(
                                text: 'Pro Tip: ',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              TextSpan(text: step.tip!),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                  .animate()
                  .fadeIn(
                    delay: const Duration(milliseconds: 400),
                    duration: const Duration(milliseconds: 400),
                  )
                  .slideY(
                    begin: 0.5,
                    duration: const Duration(milliseconds: 400),
                  ),
              ],

              const SizedBox(height: 24),

              // Progress bar
              Row(
                children: List.generate(
                  tutorialSteps.length,
                  (index) => Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.only(
                        right: index == tutorialSteps.length - 1 ? 0 : 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: index == currentStep
                            ? Colors.blue
                            : index < currentStep
                                ? Colors.green
                                : Colors.grey[700],
                      ),
                    )
                      .animate()
                      .scaleX(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  if (currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _handleSkip,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey[600]!),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Skip Tutorial',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  if (currentStep > 0) const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _handleNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                      ),
                      child: Text(
                        currentStep == tutorialSteps.length - 1
                            ? "Let's Play! 🎮"
                            : 'Next',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    )
                      .animate()
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        duration: const Duration(milliseconds: 100),
                      )
                      .then()
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        end: const Offset(1.0, 1.0),
                        duration: const Duration(milliseconds: 100),
                      ),
                  ),
                ],
              ),
            ],
          ),
        ),
      )
        .animate()
        .scale(
          begin: const Offset(0.8, 0.8),
          duration: const Duration(milliseconds: 400),
          curve: Curves.elasticOut,
        )
        .fadeIn(duration: const Duration(milliseconds: 300)),
    );
  }
}