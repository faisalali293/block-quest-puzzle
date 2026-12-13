import 'package:flutter/material.dart';

import '../../../../../domain/models/level_config.dart';
import '../../../../../domain/models/level_objective.dart';
import '../../../../core/block_colors.dart';

/// Heads-up display presenting level metadata, objective progress, and score.
class LevelHud extends StatelessWidget {
  /// Creates a HUD for [level] and current run metrics.
  const LevelHud({
    super.key,
    required this.level,
    required this.score,
    required this.movesUsed,
    required this.streak,
    required this.objectiveProgressLabel,
    required this.objectiveProgressRatio,
  });

  /// Active stage configuration.
  final LevelConfig level;

  /// Current cumulative score.
  final int score;

  /// Total moves placed so far in this run.
  final int movesUsed;

  /// Current consecutive line-clear streak.
  final int streak;

  /// Human-readable progress text for the active objective.
  final String objectiveProgressLabel;

  /// Clamped (`0.0` to `1.0`) completion ratio for the progress bar.
  final double objectiveProgressRatio;

  IconData _objectiveIcon() => switch (level.objective) {
        ScoreObjective() => Icons.stars_rounded,
        ClearLinesObjective() => Icons.view_week_rounded,
        CollectGemsObjective() => Icons.diamond_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BlockColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BlockColors.emptyCellBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                _objectiveIcon(),
                color: BlockColors.accentCyan,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  level.objective.shortLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              Text(
                objectiveProgressLabel,
                key: const Key('hud_objective_progress'),
                style: const TextStyle(
                  color: BlockColors.accentCyan,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: objectiveProgressRatio,
              minHeight: 8,
              backgroundColor: BlockColors.emptyCell,
              valueColor: const AlwaysStoppedAnimation<Color>(
                BlockColors.accentCyan,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _StatPill(
                label: 'SCORE',
                value: '$score',
                valueKey: const Key('hud_score_value'),
              ),
              const SizedBox(width: 8),
              _StatPill(
                label: 'MOVES',
                value: '$movesUsed',
                hint: '3★ ≤ ${level.threeStarMaxMoves}',
                valueKey: const Key('hud_moves_value'),
              ),
              if (streak > 1) ...<Widget>[
                const SizedBox(width: 8),
                _StatPill(
                  label: 'STREAK',
                  value: 'x$streak',
                  accentColor: BlockColors.accentGold,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    this.hint,
    this.accentColor,
    this.valueKey,
  });

  final String label;
  final String value;
  final String? hint;
  final Color? accentColor;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: BlockColors.emptyCell.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.white54,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(
                  value,
                  key: valueKey,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: accentColor ?? Colors.white,
                  ),
                ),
                if (hint != null) ...<Widget>[
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      hint!,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
