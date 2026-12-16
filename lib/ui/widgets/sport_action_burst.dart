import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/varsity_cobalt_tokens.dart';

/// Visual celebration category dispatched by sport scorekeepers and card tables.
enum SportActionKind {
  footballGoal,
  cricketSix,
  cricketFour,
  cricketWicket,
  cricketRun,
  cardDeal,
  combatStrike,
  customPoint,
}

/// Immutable event payload triggering a one-shot [SportActionBurstOverlay].
class SportActionEvent {
  const SportActionEvent({
    required this.id,
    required this.kind,
    required this.label,
    this.subtitle,
  });

  final int id;
  final SportActionKind kind;
  final String label;
  final String? subtitle;
}

/// Non-blocking celebratory overlay playing short sport-specific animations
/// while automatically respecting accessibility reduced-motion preferences.
class SportActionBurstOverlay extends StatefulWidget {
  const SportActionBurstOverlay({
    super.key,
    required this.event,
  });

  final SportActionEvent? event;

  @override
  State<SportActionBurstOverlay> createState() =>
      _SportActionBurstOverlayState();
}

class _SportActionBurstOverlayState extends State<SportActionBurstOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  SportActionEvent? _activeEvent;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _activeEvent = null);
        }
      });
  }

  @override
  void didUpdateWidget(covariant SportActionBurstOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = widget.event;
    if (incoming != null && incoming.id != oldWidget.event?.id) {
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        return;
      }
      _activeEvent = incoming;
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final event = _activeEvent;
    if (event == null || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      return const SizedBox.shrink();
    }

    final scheme = Theme.of(context).colorScheme;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = _ctrl.value;
          final opacity = t < 0.15
              ? (t / 0.15)
              : (t > 0.78 ? ((1.0 - t) / 0.22).clamp(0.0, 1.0) : 1.0);

          return Opacity(
            opacity: opacity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _SportActionPainter(
                    progress: t,
                    kind: event.kind,
                    scheme: scheme,
                  ),
                ),
                _buildAnimatedHeroProp(context, event, t, scheme),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnimatedHeroProp(
    BuildContext context,
    SportActionEvent event,
    double t,
    ColorScheme scheme,
  ) {
    final (badgeBg, badgeFg) = switch (event.kind) {
      SportActionKind.cricketWicket => (scheme.error, scheme.onError),
      SportActionKind.cricketSix ||
      SportActionKind.footballGoal => (
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
        ),
      SportActionKind.cricketFour ||
      SportActionKind.combatStrike ||
      SportActionKind.cardDeal ||
      SportActionKind.customPoint ||
      SportActionKind.cricketRun => (scheme.primary, scheme.onPrimary),
    };

    final popScale = t < 0.3
        ? Curves.easeOutBack.transform((t / 0.3).clamp(0.0, 1.0))
        : 1.0 - ((t - 0.3) * 0.08);
    final riseY = -28.0 * Curves.easeOut.transform(t);

    return Align(
      alignment: const Alignment(0, -0.18),
      child: Transform.translate(
        offset: Offset(0, riseY),
        child: Transform.scale(
          scale: popScale.clamp(0.4, 1.25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (event.kind == SportActionKind.combatStrike)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Transform.scale(
                    scale: 0.85 + 0.45 * math.sin(t * math.pi),
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: scheme.error.withValues(alpha: 0.7),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Symbols.sports_mma,
                        size: 28,
                        color: scheme.error,
                      ),
                    ),
                  ),
                )
              else if (event.kind == SportActionKind.customPoint)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Transform.rotate(
                    angle: (1 - t) * 0.35,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Symbols.bolt,
                        size: 26,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                )
              else if (event.kind == SportActionKind.cardDeal)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _CardFanGraphic(progress: t, scheme: scheme),
                ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(VarsityCobaltRadii.full),
                  boxShadow: [
                    BoxShadow(
                      color: badgeBg.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      event.label,
                      style: VarsityCobaltTypography.titleMd.copyWith(
                        color: badgeFg,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.9,
                      ),
                    ),
                    if (event.subtitle != null)
                      Text(
                        event.subtitle!,
                        style: VarsityCobaltTypography.labelSm.copyWith(
                          color: badgeFg.withValues(alpha: 0.88),
                          fontSize: 10.5,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardFanGraphic extends StatelessWidget {
  const _CardFanGraphic({
    required this.progress,
    required this.scheme,
  });

  final double progress;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final spread = Curves.easeOutBack.transform(progress.clamp(0.0, 1.0));
    const specs = [
      (angle: -0.32, dx: -24.0, suit: '♠', isRed: false),
      (angle: 0.0, dx: 0.0, suit: '♦', isRed: true),
      (angle: 0.32, dx: 24.0, suit: '♣', isRed: false),
    ];

    return SizedBox(
      width: 110,
      height: 58,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final card in specs)
            Transform.translate(
              offset: Offset(card.dx * spread, (card.dx == 0 ? -4 : 3) * spread),
              child: Transform.rotate(
                angle: card.angle * spread,
                child: Container(
                  width: 36,
                  height: 50,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: card.isRed ? scheme.error : scheme.primary,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    card.suit,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: card.isRed ? scheme.error : scheme.primary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SportActionPainter extends CustomPainter {
  const _SportActionPainter({
    required this.progress,
    required this.kind,
    required this.scheme,
  });

  final double progress;
  final SportActionKind kind;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    switch (kind) {
      case SportActionKind.footballGoal:
        _paintFlyingBall(
          canvas,
          size,
          t,
          ballColor: scheme.surfaceContainerLowest,
          seamColor: scheme.primary,
          trailColor: scheme.secondary,
          radius: 17,
          highArc: false,
        );
      case SportActionKind.cricketSix:
        _paintFlyingBall(
          canvas,
          size,
          t,
          ballColor: scheme.error,
          seamColor: Colors.white,
          trailColor: scheme.secondary,
          radius: 13,
          highArc: true,
        );
        _paintBurstRing(canvas, size, t, scheme.secondary);
      case SportActionKind.cricketFour:
        _paintBoundarySweep(canvas, size, t);
      case SportActionKind.cricketWicket:
        _paintWicketShatter(canvas, size, t);
      case SportActionKind.cricketRun:
        _paintBurstRing(canvas, size, t, scheme.primary.withValues(alpha: 0.6));
      case SportActionKind.combatStrike:
        _paintBurstRing(canvas, size, t, scheme.error);
        _paintBurstRing(
          canvas,
          size,
          (t - 0.12).clamp(0.0, 1.0),
          scheme.primary,
        );
      case SportActionKind.cardDeal:
      case SportActionKind.customPoint:
        _paintBurstRing(canvas, size, t, scheme.primary);
    }
  }

  void _paintFlyingBall(
    Canvas canvas,
    Size size,
    double t, {
    required Color ballColor,
    required Color seamColor,
    required Color trailColor,
    required double radius,
    required bool highArc,
  }) {
    final p0 = Offset(size.width * 0.12, size.height * 0.72);
    final p1 = Offset(
      size.width * 0.50,
      size.height * (highArc ? 0.08 : 0.20),
    );
    final p2 = Offset(size.width * 0.88, size.height * 0.34);

    // Quadratic bezier evaluation
    Offset bez(double u) {
      final inv = 1 - u;
      return Offset(
        inv * inv * p0.dx + 2 * inv * u * p1.dx + u * u * p2.dx,
        inv * inv * p0.dy + 2 * inv * u * p1.dy + u * u * p2.dy,
      );
    }

    // Motion trail dots
    final trailPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 1; i <= 6; i++) {
      final u = (t - i * 0.045).clamp(0.0, 1.0);
      final pos = bez(u);
      trailPaint.color = trailColor.withValues(alpha: (0.45 - i * 0.06).clamp(0.05, 0.5));
      canvas.drawCircle(pos, (radius * (1 - i * 0.11)).clamp(2.0, radius), trailPaint);
    }

    final ballCenter = bez(t);
    canvas.drawCircle(
      ballCenter,
      radius,
      Paint()..color = ballColor,
    );
    canvas.drawCircle(
      ballCenter,
      radius,
      Paint()
        ..color = seamColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Spinning pentagon / seam lines
    final spin = t * math.pi * 4;
    final seamPaint = Paint()
      ..color = seamColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (var k = 0; k < 3; k++) {
      final a = spin + k * (math.pi * 2 / 3);
      canvas.drawLine(
        ballCenter,
        ballCenter + Offset(math.cos(a) * radius * 0.8, math.sin(a) * radius * 0.8),
        seamPaint,
      );
    }
  }

  void _paintBoundarySweep(Canvas canvas, Size size, double t) {
    final y = size.height * 0.44;
    final startX = size.width * 0.08;
    final endX = size.width * (0.08 + 0.84 * t);

    final ropePaint = Paint()
      ..color = scheme.secondary.withValues(alpha: 0.75)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(startX, y), Offset(endX, y), ropePaint);

    // Fast racing cricket ball on boundary rope
    final ball = Offset(endX, y);
    canvas.drawCircle(ball, 11, Paint()..color = scheme.error);
    canvas.drawCircle(
      ball,
      11,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  void _paintWicketShatter(Canvas canvas, Size size, double t) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.48;
    final stumpPaint = Paint()
      ..color = scheme.onSurface
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;

    // Center stump tilts slightly; left & right stumps fly outward
    final offsets = [
      (dx: -14.0 - 24.0 * t, angle: -0.65 * t),
      (dx: 0.0, angle: 0.12 * t),
      (dx: 14.0 + 26.0 * t, angle: 0.72 * t),
    ];
    for (final s in offsets) {
      canvas.save();
      canvas.translate(cx + s.dx, cy + 20);
      canvas.rotate(s.angle);
      canvas.drawLine(Offset.zero, const Offset(0, -48), stumpPaint);
      canvas.restore();
    }

    // Flying red ball passing stumps
    final ballPos = Offset(cx - 80 + 160 * t, cy - 8 - 16 * t);
    canvas.drawCircle(ballPos, 9, Paint()..color = scheme.error);
  }

  void _paintBurstRing(
    Canvas canvas,
    Size size,
    double t,
    Color color,
  ) {
    final center = Offset(size.width * 0.5, size.height * 0.42);
    final radius = 28.0 + 96.0 * t;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (5.0 * (1 - t)).clamp(1.0, 5.0)
      ..color = color.withValues(alpha: (0.65 * (1 - t)).clamp(0.0, 1.0));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _SportActionPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.kind != kind ||
      oldDelegate.scheme != scheme;
}
