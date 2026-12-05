import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Finite celebratory confetti burst overlay shown when entering or winning a completed tournament.
class ConfettiBurstOverlay extends StatefulWidget {
  const ConfettiBurstOverlay({
    super.key,
    required this.triggerKey,
    this.duration = const Duration(milliseconds: 2400),
  });

  /// Change or supply a non-null key value when a burst should play.
  final Object? triggerKey;
  final Duration duration;

  @override
  State<ConfettiBurstOverlay> createState() => _ConfettiBurstOverlayState();
}

class _ConfettiBurstOverlayState extends State<ConfettiBurstOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _particles = _generateParticles(48);
    if (widget.triggerKey != null) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant ConfettiBurstOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerKey != null && widget.triggerKey != oldWidget.triggerKey) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_Particle> _generateParticles(int count) {
    final rng = math.Random(2026);
    const palette = [
      Color(0xFF0037B0),
      Color(0xFF82F5C1),
      Color(0xFFFFC107),
      Color(0xFFBA1A1A),
      Color(0xFF68DBA9),
      Color(0xFFB7C4FF),
    ];
    return [
      for (var i = 0; i < count; i++)
        _Particle(
          xFraction: rng.nextDouble(),
          startDelay: rng.nextDouble() * 0.2,
          speed: 0.65 + rng.nextDouble() * 0.55,
          swayAmplitude: 14 + rng.nextDouble() * 24,
          swayPhase: rng.nextDouble() * math.pi * 2,
          size: 6 + rng.nextDouble() * 6,
          color: palette[i % palette.length],
          spinSpeed: (rng.nextDouble() - 0.5) * 8,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (widget.triggerKey == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.isDismissed || _controller.isCompleted) {
            return const SizedBox.shrink();
          }
          return CustomPaint(
            painter: _ConfettiPainter(
              progress: _controller.value,
              particles: _particles,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.xFraction,
    required this.startDelay,
    required this.speed,
    required this.swayAmplitude,
    required this.swayPhase,
    required this.size,
    required this.color,
    required this.spinSpeed,
  });

  final double xFraction;
  final double startDelay;
  final double speed;
  final double swayAmplitude;
  final double swayPhase;
  final double size;
  final Color color;
  final double spinSpeed;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.progress,
    required this.particles,
  });

  final double progress;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final localT = ((progress - p.startDelay) / (1 - p.startDelay)).clamp(0.0, 1.0);
      if (localT <= 0) continue;

      final y = -20 + (size.height * 0.85) * localT * p.speed;
      final x = (p.xFraction * size.width) +
          math.sin(localT * math.pi * 3 + p.swayPhase) * p.swayAmplitude;
      final alpha = (1 - Curves.easeIn.transform(localT)).clamp(0.0, 1.0);

      final paint = Paint()
        ..color = p.color.withValues(alpha: alpha)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(localT * p.spinSpeed);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.55,
          ),
          const Radius.circular(1.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
