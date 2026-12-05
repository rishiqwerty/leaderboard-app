import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/models/competition.dart';

/// Displays either elapsed score-lock status or a live countdown until lock.
class ScoreLockCountdownText extends StatefulWidget {
  const ScoreLockCountdownText({
    super.key,
    required this.competition,
    this.style,
    this.lockedPrefix = 'Scores locked',
    this.unlockableLabel = 'Scores stay editable',
    this.countdownPrefix = 'Scores lock in',
  });

  final Competition competition;
  final TextStyle? style;
  final String lockedPrefix;
  final String unlockableLabel;
  final String countdownPrefix;

  @override
  State<ScoreLockCountdownText> createState() =>
      _ScoreLockCountdownTextState();
}

class _ScoreLockCountdownTextState extends State<ScoreLockCountdownText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant ScoreLockCountdownText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.competition.completedAt != widget.competition.completedAt ||
        oldWidget.competition.scoreLockHours !=
            widget.competition.scoreLockHours ||
        oldWidget.competition.status != widget.competition.status) {
      _syncTimer();
    }
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    final comp = widget.competition;
    if (comp.status != CompetitionStatus.completed ||
        comp.completedAt == null ||
        comp.scoreLockHours == null) {
      return;
    }
    final now = DateTime.now().toUtc();
    if (!comp.isScoreLockedAt(now)) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {});
        if (widget.competition.isScoreLockedAt(DateTime.now().toUtc())) {
          _timer?.cancel();
          _timer = null;
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final totalSecs = d.inSeconds.clamp(0, 999999);
    final hours = totalSecs ~/ 3600;
    final mins = (totalSecs % 3600) ~/ 60;
    final secs = totalSecs % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours}h ${two(mins)}m ${two(secs)}s';
    }
    if (mins > 0) {
      return '${mins}m ${two(secs)}s';
    }
    return '${secs}s';
  }

  @override
  Widget build(BuildContext context) {
    final comp = widget.competition;
    final lockHours = comp.scoreLockHours;
    if (lockHours == null) {
      return Text(
        widget.unlockableLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: widget.style,
      );
    }

    final completedAt = comp.completedAt;
    if (comp.status != CompetitionStatus.completed || completedAt == null) {
      return Text(
        'Scores lock ${lockHours}h after completion',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: widget.style,
      );
    }

    final now = DateTime.now().toUtc();
    final lockAt = completedAt.add(Duration(hours: lockHours));
    final remaining = lockAt.difference(now);

    final text = remaining <= Duration.zero
        ? '${widget.lockedPrefix} (${lockHours}h elapsed)'
        : '${widget.countdownPrefix} ${_formatDuration(remaining)}';

    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: widget.style,
    );
  }
}
