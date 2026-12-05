import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/app_settings.dart';

/// Finite celebratory confetti burst overlay shown when entering or winning a completed tournament.
class ConfettiBurstOverlay extends StatefulWidget {
  const ConfettiBurstOverlay({
    super.key,
    required this.triggerKey,
    this.style = AppConfettiStyle.classicShower,
    this.duration = const Duration(milliseconds: 2400),
  });

  /// Change or supply a non-null key value when a burst should play.
  final Object? triggerKey;
  final AppConfettiStyle style;
  final Duration duration;

  @override
  State<ConfettiBurstOverlay> createState() => _ConfettiBurstOverlayState();
}

class _ConfettiBurstOverlayState extends State<ConfettiBurstOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _particles = _generateParticles(52, widget.style);
    if (widget.triggerKey != null && widget.style != AppConfettiStyle.none) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant ConfettiBurstOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.style != widget.style) {
      _particles = _generateParticles(52, widget.style);
    }
    if (widget.style == AppConfettiStyle.none) {
      _controller.stop();
      return;
    }
    if (widget.triggerKey != null && widget.triggerKey != oldWidget.triggerKey) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_Particle> _generateParticles(int count, AppConfettiStyle style) {
    final rng = math.Random(2026);
    final palette = style == AppConfettiStyle.goldShimmer
        ? const [
            Color(0xFFFFD54F),
            Color(0xFFFFB300),
            Color(0xFFFFE082),
            Color(0xFFFF8F00),
            Color(0xFFFFFFFF),
          ]
        : const [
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
          angle: -math.pi * 0.8 + rng.nextDouble() * math.pi * 0.6,
          radialSpeed: 0.55 + rng.nextDouble() * 0.55,
          size: 6 + rng.nextDouble() * 6,
          color: palette[i % palette.length],
          spinSpeed: (rng.nextDouble() - 0.5) * 8,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (widget.triggerKey == null || widget.style == AppConfettiStyle.none) {
      return const SizedBox.shrink();
    }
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
              style: widget.style,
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
    required this.angle,
    required this.radialSpeed,
    required this.size,
    required this.color,
    required this.spinSpeed,
  });

  final double xFraction;
  final double startDelay;
  final double speed;
  final double swayAmplitude;
  final double swayPhase;
  final double angle;
  final double radialSpeed;
  final double size;
  final Color color;
  final double spinSpeed;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.progress,
    required this.particles,
    required this.style,
  });

  final double progress;
  final List<_Particle> particles;
  final AppConfettiStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    for (var idx = 0; idx < particles.length; idx++) {
      final p = particles[idx];
      final localT = ((progress - p.startDelay) / (1 - p.startDelay)).clamp(0.0, 1.0);
      if (localT <= 0) continue;

      final alpha = (1 - Curves.easeIn.transform(localT)).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = p.color.withValues(alpha: alpha)
        ..style = PaintingStyle.fill;

      late final double x;
      late final double y;
      if (style == AppConfettiStyle.trophyCannon) {
        final originX = idx.isEven ? size.width * 0.12 : size.width * 0.88;
        final originY = size.height * 0.72;
        final spreadDir = idx.isEven ? 1.0 : -1.0;
        final vx = spreadDir * (90 + p.radialSpeed * 220);
        final vy = -(320 + p.radialSpeed * 240);
        const gravity = 460.0;
        x = originX + vx * localT;
        y = originY + vy * localT + 0.5 * gravity * localT * localT;
      } else {
        y = -20 + (size.height * 0.85) * localT * p.speed;
        x = (p.xFraction * size.width) +
            math.sin(localT * math.pi * 3 + p.swayPhase) * p.swayAmplitude;
      }

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(localT * p.spinSpeed);
      if (style == AppConfettiStyle.goldShimmer) {
        canvas.drawCircle(Offset.zero, p.size * 0.42, paint);
      } else {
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
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.style != style;
}
