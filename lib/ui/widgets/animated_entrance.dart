import 'package:flutter/material.dart';

import '../theme/varsity_cobalt_tokens.dart';

/// Smooth surface entrance animation matching `surface-enter` (180ms, cubic-bezier(0.2, 0, 0, 1)).
class StaggeredEntrance extends StatelessWidget {
  const StaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
  });

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    final delayMs = (index.clamp(0, 6)) * 35;
    final duration = Duration(
      milliseconds: VarsityCobaltMotion.surfaceEnter.inMilliseconds + delayMs,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: const Cubic(0.2, 0, 0, 1),
      builder: (context, value, widget) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 12),
            child: widget,
          ),
        );
      },
      child: child,
    );
  }
}

/// Mechanical scoreboard digit animation matching `state-change` feedback.
class AnimatedScoreDigit extends StatelessWidget {
  const AnimatedScoreDigit({
    super.key,
    required this.score,
    required this.style,
  });

  final int score;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 140),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.78, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
      child: Text(
        '$score',
        key: ValueKey<int>(score),
        style: style,
      ),
    );
  }
}

/// Tactile press-scale wrapper (`100ms ease-out`) for buttons and cards.
class TactileScale extends StatefulWidget {
  const TactileScale({
    super.key,
    required this.child,
    this.onTap,
  });

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<TactileScale> createState() => _TactileScaleState();
}

class _TactileScaleState extends State<TactileScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _pressed = false),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: VarsityCobaltMotion.stateChange,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
