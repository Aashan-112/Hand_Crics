import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import '../config/theme.dart';

class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller1;
  late AnimationController _controller2;
  late AnimationController _controller3;
  late AnimationController _particleController;
  late AnimationController _waveController;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _controller1 = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    
    _controller2 = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    )..repeat();
    
    _controller3 = AnimationController(
      duration: const Duration(seconds: 25),
      vsync: this,
    )..repeat();
    
    _particleController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();
    
    _waveController = AnimationController(
      duration: const Duration(seconds: 12),
      vsync: this,
    )..repeat();
    
    _shimmerController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    _controller3.dispose();
    _particleController.dispose();
    _waveController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(
                  const Color(0xFF0F172A),
                  AppTheme.primaryBlue.withOpacity(0.1),
                  _shimmerController.value * 0.1,
                )!,
                Color.lerp(
                  const Color(0xFF1E293B),
                  AppTheme.hotPink.withOpacity(0.05),
                  _shimmerController.value * 0.08,
                )!,
                Color.lerp(
                  const Color(0xFF334155),
                  AppTheme.primaryBlue.withOpacity(0.08),
                  _shimmerController.value * 0.06,
                )!,
              ],
            ),
          ),
          child: Stack(
            children: [
              // Wave effect overlay
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _waveController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: WaveEffectPainter(
                        animation: _waveController,
                        color: AppTheme.primaryBlue.withOpacity(0.03),
                      ),
                    );
                  },
                ),
              ),
              
              // Enhanced floating orbs
              AnimatedBuilder(
                animation: _controller1,
                builder: (context, child) {
                  return Positioned(
                    left: MediaQuery.of(context).size.width * 0.1 +
                        (MediaQuery.of(context).size.width * 0.3) *
                            (0.5 + 0.5 * sin(_controller1.value * 2 * pi)),
                    top: MediaQuery.of(context).size.height * 0.2 +
                        (MediaQuery.of(context).size.height * 0.3) *
                            (0.5 + 0.5 * cos(_controller1.value * 2 * pi)),
                    child: Shimmer.fromColors(
                      baseColor: AppTheme.primaryBlue.withOpacity(0.2),
                      highlightColor: AppTheme.primaryBlue.withOpacity(0.4),
                      period: const Duration(milliseconds: 2000),
                      child: Container(
                        width: 100 + sin(_controller1.value * 4 * pi) * 10,
                        height: 100 + sin(_controller1.value * 4 * pi) * 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppTheme.primaryBlue.withOpacity(0.4),
                              AppTheme.primaryBlue.withOpacity(0.2),
                              AppTheme.primaryBlue.withOpacity(0.1),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.4, 0.7, 1.0],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryBlue.withOpacity(0.2),
                              blurRadius: 30,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

          AnimatedBuilder(
            animation: _controller2,
            builder: (context, child) {
              return Positioned(
                right: MediaQuery.of(context).size.width * 0.1 +
                    (MediaQuery.of(context).size.width * 0.4) *
                        (0.5 + 0.5 * (sin(_controller2.value * 2 * 3.14159 + 1))),
                top: MediaQuery.of(context).size.height * 0.4 +
                    (MediaQuery.of(context).size.height * 0.2) *
                        (0.5 + 0.5 * (cos(_controller2.value * 2 * 3.14159 + 1))),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.purple.withOpacity(0.2),
                        Colors.purple.withOpacity(0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          AnimatedBuilder(
            animation: _controller3,
            builder: (context, child) {
              return Positioned(
                left: MediaQuery.of(context).size.width * 0.2 +
                    (MediaQuery.of(context).size.width * 0.5) *
                        (0.5 + 0.5 * (sin(_controller3.value * 2 * 3.14159 + 2))),
                bottom: MediaQuery.of(context).size.height * 0.1 +
                    (MediaQuery.of(context).size.height * 0.2) *
                        (0.5 + 0.5 * (cos(_controller3.value * 2 * 3.14159 + 2))),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.green.withOpacity(0.2),
                        Colors.green.withOpacity(0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

              // Floating particle field
              AnimatedBuilder(
                animation: _particleController,
                builder: (context, child) {
                  return Positioned.fill(
                    child: CustomPaint(
                      painter: FloatingParticlesPainter(
                        animation: _particleController,
                        particleCount: 15,
                      ),
                    ),
                  );
                },
              ),
              
              // Enhanced static decorative elements
              ...List.generate(8, (index) {
                final delay = index * 200;
                final size = 2.0 + (index % 3) * 2;
                final colors = [
                  AppTheme.primaryBlue,
                  AppTheme.hotPink,
                  AppTheme.sunshineYellow,
                  AppTheme.grassGreen,
                  AppTheme.vibrantOrange,
                ];
                
                return Positioned(
                  top: 50.0 + (index * 80) % MediaQuery.of(context).size.height,
                  right: 30.0 + (index * 60) % 200,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors[index % colors.length],
                      boxShadow: [
                        BoxShadow(
                          color: colors[index % colors.length].withOpacity(0.4),
                          blurRadius: size * 2,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  )
                      .animate(
                        delay: Duration(milliseconds: delay),
                        onPlay: (controller) => controller.repeat(),
                      )
                      .fadeIn(duration: 1000.ms)
                      .then()
                      .fadeOut(duration: 1000.ms)
                      .scaleXY(
                        begin: 0.5,
                        end: 1.5,
                        duration: 2000.ms,
                        curve: Curves.easeInOut,
                      )
                      .then()
                      .scaleXY(
                        begin: 1.5,
                        end: 0.5,
                        duration: 2000.ms,
                        curve: Curves.easeInOut,
                      ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class WaveEffectPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;
  
  WaveEffectPainter({
    required this.animation,
    required this.color,
  }) : super(repaint: animation);
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    final path = Path();
    final waveHeight = 30;
    final waveCount = 3;
    
    for (int wave = 0; wave < waveCount; wave++) {
      path.reset();
      path.moveTo(0, size.height * 0.5);
      
      for (double x = 0; x <= size.width; x += 5) {
        final y = size.height * 0.5 +
            sin((x / size.width * 4 * pi) + 
                (animation.value * 2 * pi) + 
                (wave * pi / 2)) * waveHeight * (0.3 + wave * 0.2);
        path.lineTo(x, y);
      }
      
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();
      
      canvas.drawPath(path, paint);
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class FloatingParticlesPainter extends CustomPainter {
  final Animation<double> animation;
  final int particleCount;
  
  FloatingParticlesPainter({
    required this.animation,
    required this.particleCount,
  }) : super(repaint: animation);
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;
    
    for (int i = 0; i < particleCount; i++) {
      // Create deterministic particle properties
      final seedX = (i * 12345) % 1000;
      final seedY = (i * 67890) % 1000;
      final seedSpeed = (i * 54321) % 1000;
      final seedColor = i % 5;
      
      // Calculate floating motion
      final baseX = (seedX / 1000.0) * size.width;
      final baseY = (seedY / 1000.0) * size.height;
      
      final speed = 0.1 + (seedSpeed / 1000.0) * 0.3;
      final offsetX = sin(animation.value * 2 * pi * speed + i) * 40;
      final offsetY = cos(animation.value * 2 * pi * speed * 0.7 + i) * 30;
      
      final x = baseX + offsetX;
      final y = baseY + offsetY;
      
      // Particle appearance
      final opacity = 0.1 + sin(animation.value * 4 * pi + i) * 0.05;
      final radius = 1.0 + sin(animation.value * 3 * pi + i) * 0.5;
      
      // Color selection
      final colors = [
        AppTheme.primaryBlue,
        AppTheme.hotPink,
        AppTheme.sunshineYellow,
        AppTheme.grassGreen,
        AppTheme.vibrantOrange,
      ];
      
      paint.color = colors[seedColor].withOpacity(opacity.clamp(0.0, 0.2));
      
      // Draw particle with glow
      canvas.drawCircle(Offset(x, y), radius, paint);
      
      // Add inner glow
      if (opacity > 0.12) {
        paint.color = Colors.white.withOpacity(opacity * 0.3);
        canvas.drawCircle(Offset(x, y), radius * 0.4, paint);
      }
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
