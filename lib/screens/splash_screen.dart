import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _ballController;
  late AnimationController _rippleController;
  late AnimationController _textController;
  late AnimationController _backgroundController;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers
    _ballController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );

    _startAnimationSequence();
  }

  void _startAnimationSequence() async {
    // Start background animation
    _backgroundController.repeat();
    
    // Delay then start ball animation
    await Future.delayed(const Duration(milliseconds: 500));
    _ballController.forward();
    
    // Start ripple effect when ball lands
    await Future.delayed(const Duration(milliseconds: 800));
    _rippleController.forward();
    
    // Start text animation
    await Future.delayed(const Duration(milliseconds: 200));
    _textController.forward();
    
    // Navigate to home after total animation time
    await Future.delayed(const Duration(milliseconds: 2000));
    if (mounted) {
      context.go('/');
    }
  }

  @override
  void dispose() {
    _ballController.dispose();
    _rippleController.dispose();
    _textController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E293B),
              Color(0xFF334155),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Animated Background Particles
            _buildAnimatedBackground(),
            
            // Main Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated Cricket Ball
                  _buildAnimatedCricketBall(),
                  
                  const SizedBox(height: 60),
                  
                  // App Title with Effects
                  _buildAnimatedTitle(),
                  
                  const SizedBox(height: 20),
                  
                  // Subtitle
                  _buildAnimatedSubtitle(),
                  
                  const SizedBox(height: 80),
                  
                  // Loading Animation
                  _buildLoadingAnimation(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _backgroundController,
      builder: (context, child) {
        return Stack(
          children: List.generate(6, (index) {
            final offset = _backgroundController.value * 2 * pi + index * pi / 3;
            return Positioned(
              left: MediaQuery.of(context).size.width * 0.2 + 
                    sin(offset) * 30,
              top: MediaQuery.of(context).size.height * 0.1 * (index + 1) +
                   cos(offset) * 20,
              child: Container(
                width: 8 + index * 2,
                height: 8 + index * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryBlue.withOpacity(0.3),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryBlue.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildAnimatedCricketBall() {
    return AnimatedBuilder(
      animation: _ballController,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Ripple Effects
            AnimatedBuilder(
              animation: _rippleController,
              builder: (context, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: List.generate(3, (index) {
                    final rippleValue = (_rippleController.value - index * 0.3).clamp(0.0, 1.0);
                    return Container(
                      width: 200 + rippleValue * 100,
                      height: 200 + rippleValue * 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.hotPink.withOpacity(0.4 - rippleValue * 0.4),
                          width: 3,
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
            
            // App Logo (animated)
            Transform.translate(
              offset: Offset(0, -_ballController.value * 50 + _ballController.value * _ballController.value * 50),
              child: Transform.scale(
                scale: 0.9 + _ballController.value * 0.2,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 20,
                        spreadRadius: 6,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAnimatedTitle() {
    return AnimatedBuilder(
      animation: _textController,
      builder: (context, child) {
        return Opacity(
          opacity: _textController.value,
          child: Transform.scale(
            scale: 0.8 + _textController.value * 0.2,
            child: ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [
                  AppTheme.primaryBlue,
                  AppTheme.hotPink,
                  AppTheme.sunshineYellow,
                ],
              ).createShader(bounds),
              child: const Text(
                'Wicket Whiz Kids',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
                textAlign: TextAlign.center,
              ),
            )
                .animate()
                .shimmer(
                  duration: 2000.ms,
                  color: Colors.white.withOpacity(0.3),
                )
                .then()
                .shimmer(
                  duration: 2000.ms,
                  color: AppTheme.hotPink.withOpacity(0.4),
                ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedSubtitle() {
    return AnimatedBuilder(
      animation: _textController,
      builder: (context, child) {
        return Opacity(
          opacity: _textController.value,
          child: Text(
            '🏏 Hand Cricket Championship 🏏',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.8),
              letterSpacing: 1,
            ),
            textAlign: TextAlign.center,
          )
              .animate(delay: 300.ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.3, end: 0, duration: 600.ms),
        );
      },
    );
  }

  Widget _buildLoadingAnimation() {
    return Column(
      children: [
        Text(
          'Loading...',
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: 200,
          child: LinearProgressIndicator(
            backgroundColor: Colors.white.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
            minHeight: 4,
          ),
        )
            .animate(onPlay: (controller) => controller.repeat())
            .shimmer(duration: 1500.ms, color: AppTheme.hotPink.withOpacity(0.3)),
      ],
    )
        .animate(delay: 1000.ms)
        .fadeIn(duration: 800.ms)
        .slideY(begin: 0.5, end: 0, duration: 600.ms);
  }
}