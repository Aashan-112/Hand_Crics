import 'dart:math';
import 'package:flutter/material.dart';

class ParticleEffectPainter extends CustomPainter {
  final Animation<double> animation;
  final int particleCount;
  final List<Particle> _particles = [];
  final Random _random = Random();

  ParticleEffectPainter({
    required this.animation,
    required this.particleCount,
  }) : super(repaint: animation) {
    _initParticles();
  }

  void _initParticles() {
    for (int i = 0; i < particleCount; i++) {
      _particles.add(Particle(
        size: _random.nextDouble() * 8 + 2,
        position: Offset(
          _random.nextDouble() * 400,
          _random.nextDouble() * 800,
        ),
        color: _getRandomColor(),
        speed: _random.nextDouble() * 2 + 0.5,
      ));
    }
  }

  Color _getRandomColor() {
    final colors = [
      Colors.blue.withOpacity(0.2),
      Colors.purple.withOpacity(0.2),
      Colors.pink.withOpacity(0.2),
      Colors.yellow.withOpacity(0.2),
      Colors.green.withOpacity(0.2),
    ];
    return colors[_random.nextInt(colors.length)];
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < _particles.length; i++) {
      final particle = _particles[i];
      
      final offsetX = sin(animation.value * 2 * pi + i) * 20;
      final offsetY = cos(animation.value * 2 * pi + i * 0.7) * 15;
      
      final position = Offset(
        (particle.position.dx + offsetX) % size.width,
        (particle.position.dy + offsetY) % size.height,
      );
      
      final opacity = (0.1 + sin(animation.value * 2 * pi + i * 0.5) * 0.1).clamp(0.0, 0.2);
      final color = particle.color.withOpacity(opacity);
      
      canvas.drawCircle(
        position,
        particle.size,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class Particle {
  final double size;
  final Offset position;
  final Color color;
  final double speed;

  Particle({
    required this.size,
    required this.position,
    required this.color,
    required this.speed,
  });
}