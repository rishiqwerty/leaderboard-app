import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../games/cricket/cricket_models.dart';
import '../../../ui/theme/varsity_cobalt_tokens.dart';

/// Result returned when an interactive coin toss is completed before a match starts.
class CricketTossResult {
  const CricketTossResult({
    required this.tossWinnerSlot,
    required this.decision,
    required this.landedHeads,
  });

  final int tossWinnerSlot;
  final CricketTossDecision decision;
  final bool landedHeads;

  int get battingFirstSlot => decision == CricketTossDecision.bat
      ? tossWinnerSlot
      : (tossWinnerSlot == 1 ? 2 : 1);
}

/// Shows an animated coin toss dialog that randomly picks a winner, announces it,
/// and asks the winning team whether they choose to bat or bowl first.
Future<CricketTossResult?> showCricketCoinTossDialog(
  BuildContext context, {
  required String team1Name,
  required String team2Name,
  CricketTossDecision initialDecision = CricketTossDecision.bat,
  String confirmLabel = 'Start Play',
  bool autoFlipOnOpen = true,
  math.Random? random,
}) {
  return showDialog<CricketTossResult>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => _CricketCoinTossDialog(
      team1Name: team1Name,
      team2Name: team2Name,
      initialDecision: initialDecision,
      confirmLabel: confirmLabel,
      autoFlipOnOpen: autoFlipOnOpen,
      random: random,
    ),
  );
}

class _CricketCoinTossDialog extends StatefulWidget {
  const _CricketCoinTossDialog({
    required this.team1Name,
    required this.team2Name,
    required this.initialDecision,
    required this.confirmLabel,
    required this.autoFlipOnOpen,
    this.random,
  });

  final String team1Name;
  final String team2Name;
  final CricketTossDecision initialDecision;
  final String confirmLabel;
  final bool autoFlipOnOpen;
  final math.Random? random;

  @override
  State<_CricketCoinTossDialog> createState() => _CricketCoinTossDialogState();
}

class _CricketCoinTossDialogState extends State<_CricketCoinTossDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late CricketTossDecision _decision;
  bool _isFlipping = false;
  bool? _landedHeads;
  int? _winnerSlot;
  int? _pendingWinnerSlot;
  bool _didAutoFlip = false;

  @override
  void initState() {
    super.initState();
    _decision = widget.initialDecision;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() {
            _isFlipping = false;
            _winnerSlot = _pendingWinnerSlot;
          });
        }
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.autoFlipOnOpen && !_didAutoFlip) {
      _didAutoFlip = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _flipCoin();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flipCoin() {
    final rng = widget.random ?? math.Random();
    final winner = rng.nextBool() ? 1 : 2;
    // Team 1 maps to Heads, Team 2 maps to Tails for visual coin face alignment.
    final landedHeads = winner == 1;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    setState(() {
      _landedHeads = landedHeads;
      _pendingWinnerSlot = winner;
      _winnerSlot = reduceMotion ? winner : null;
      _isFlipping = !reduceMotion;
    });
    if (!reduceMotion) {
      _controller.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final winnerName = _winnerSlot == null
        ? null
        : (_winnerSlot == 1 ? widget.team1Name : widget.team2Name);
    final batFirstName = _winnerSlot == null
        ? null
        : ((_decision == CricketTossDecision.bat
                  ? _winnerSlot!
                  : (_winnerSlot! == 1 ? 2 : 1)) ==
              1
            ? widget.team1Name
            : widget.team2Name);

    return AlertDialog(
      title: const Text('Cricket Coin Toss'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Animated 3D flipping coin stage
              SizedBox(
                height: 128,
                child: Center(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final t = Curves.easeOutCubic.transform(_controller.value);
                      final spinTurns = _isFlipping
                          ? t * math.pi * 6
                          : ((_landedHeads ?? true) ? 0.0 : math.pi);
                      final bounce = _isFlipping
                          ? -math.sin(t * math.pi) * 24.0
                          : 0.0;
                      final cosVal = math.cos(spinTurns);
                      final showHeads =
                          _isFlipping ? cosVal >= 0 : (_landedHeads ?? true);

                      return Transform.translate(
                        offset: Offset(0, bounce),
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.002)
                            ..rotateX(spinTurns),
                          child: Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                center: const Alignment(-0.3, -0.3),
                                colors: showHeads
                                    ? const [
                                        Color(0xFFFFE082),
                                        Color(0xFFF5B731),
                                        Color(0xFFB45309),
                                      ]
                                    : const [
                                        Color(0xFFE2E8F0),
                                        Color(0xFF94A3B8),
                                        Color(0xFF475569),
                                      ],
                              ),
                              border: Border.all(
                                color: showHeads
                                    ? const Color(0xFFFFF8E1)
                                    : Colors.white70,
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.rotationX(
                                !_isFlipping && !showHeads ? math.pi : 0.0,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    showHeads
                                        ? Symbols.stars
                                        : Symbols.sports_cricket,
                                    size: 28,
                                    color: showHeads
                                        ? const Color(0xFF451A03)
                                        : const Color(0xFF0F172A),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    showHeads ? 'HEADS' : 'TAILS',
                                    style: VarsityCobaltTypography.labelSm
                                        .copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: showHeads
                                              ? const Color(0xFF451A03)
                                              : const Color(0xFF0F172A),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: VarsityCobaltSpacing.gutterSm),

              if (_isFlipping)
                Column(
                  children: [
                    Text(
                      'Flipping coin between ${widget.team1Name} & ${widget.team2Name}...',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                )
              else if (_winnerSlot != null) ...[
                // Celebratory Toss Winner Announcement Card
                AnimatedScale(
                  scale: 1.0,
                  duration: VarsityCobaltMotion.stateChange,
                  child: Container(
                    padding: const EdgeInsets.all(VarsityCobaltSpacing.gutterMd),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius:
                          BorderRadius.circular(VarsityCobaltRadii.md),
                      border: Border.all(
                        color: scheme.secondary.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Symbols.emoji_events,
                          color: scheme.onSecondaryContainer,
                          size: 24,
                        ),
                        const SizedBox(width: VarsityCobaltSpacing.gutterSm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$winnerName won the toss!',
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSecondaryContainer,
                                ),
                              ),
                              Text(
                                '$batFirstName will bat first',
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSecondaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterMd),
                Text(
                  'What does $winnerName choose?',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                SegmentedButton<CricketTossDecision>(
                  segments: CricketTossDecision.values
                      .map(
                        (d) => ButtonSegment(
                          value: d,
                          label: Text(d.label),
                        ),
                      )
                      .toList(),
                  selected: {_decision},
                  onSelectionChanged: (sel) =>
                      setState(() => _decision = sel.first),
                ),
                const SizedBox(height: VarsityCobaltSpacing.gutterXs),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _flipCoin,
                    icon: const Icon(Symbols.refresh, size: 16),
                    label: const Text('Retoss'),
                  ),
                ),
              ] else ...[
                Text(
                  'Flip the coin to randomly decide whether ${widget.team1Name} or ${widget.team2Name} wins the toss.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isFlipping ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        if (_winnerSlot == null)
          FilledButton.icon(
            onPressed: _isFlipping ? null : _flipCoin,
            icon: const Icon(Symbols.toll, size: 18),
            label: Text(_isFlipping ? 'Flipping...' : 'Flip Coin'),
          )
        else
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).pop(
                CricketTossResult(
                  tossWinnerSlot: _winnerSlot!,
                  decision: _decision,
                  landedHeads: _landedHeads ?? (_winnerSlot == 1),
                ),
              );
            },
            icon: const Icon(Symbols.check, size: 18),
            label: Text(widget.confirmLabel),
          ),
      ],
    );
  }
}
