import 'package:flutter/material.dart';

import '../../../../../domain/models/level_config.dart';
import '../../../../core/block_colors.dart';
import '../../view_models/game_view_model.dart';

/// Modal result overlay shown when a level is won or runs out of valid moves.
class LevelResultDialog extends StatelessWidget {
  /// Creates a result card for [status] and [level].
  const LevelResultDialog({
    super.key,
    required this.level,
    required this.status,
    required this.score,
    required this.movesUsed,
    required this.objectiveProgressLabel,
    required this.hasNextLevel,
    required this.onNextLevel,
    required this.onRetry,
    required this.onBackToLevels,
  });

  /// Completed or failed stage configuration.
  final LevelConfig level;

  /// End-of-run outcome status.
  final GameStatus status;

  /// Final score reached during this run.
  final int score;

  /// Total moves placed during this run.
  final int movesUsed;

  /// Formatted objective progress string.
  final String objectiveProgressLabel;

  /// Whether a subsequent stage exists in the campaign.
  final bool hasNextLevel;

  /// Invoked when the player taps Next Level.
  final VoidCallback onNextLevel;

  /// Invoked when the player taps Replay or Try Again.
  final VoidCallback onRetry;

  /// Invoked when the player returns to the level selection screen.
  final VoidCallback onBackToLevels;

  @override
  Widget build(BuildContext context) {
    final wonStars = switch (status) {
      WonStatus(:final starsEarned) => starsEarned,
      PlayingStatus() || OutOfMovesStatus() => null,
    };

    final isWin = wonStars != null;

    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.72),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Container(
              key: Key(isWin ? 'level_win_dialog' : 'level_fail_dialog'),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: BlockColors.surfaceCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isWin
                      ? BlockColors.accentGold.withValues(alpha: 0.55)
                      : BlockColors.emptyCellBorder,
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    isWin
                        ? Icons.emoji_events_rounded
                        : Icons.grid_off_rounded,
                    size: 46,
                    color: isWin
                        ? BlockColors.accentGold
                        : const Color(0xFFFB7185),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isWin
                        ? 'Level ${level.number} Cleared!'
                        : 'Out of Moves',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isWin
                        ? level.title
                        : 'No remaining block fits on the board.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 16),
                  if (wonStars != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        for (var star = 1; star <= 3; star++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(
                              star <= wonStars
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 40,
                              color: star <= wonStars
                                  ? BlockColors.accentGold
                                  : Colors.white24,
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: BlockColors.boardFrame,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: <Widget>[
                        _MetricColumn(label: 'SCORE', value: '$score'),
                        _MetricColumn(label: 'MOVES', value: '$movesUsed'),
                        _MetricColumn(
                          label: 'GOAL',
                          value: objectiveProgressLabel,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (isWin && hasNextLevel)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('next_level_button'),
                        onPressed: onNextLevel,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text('Next Level'),
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('retry_level_button'),
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(isWin ? 'Play Again' : 'Try Again'),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      if (isWin && hasNextLevel) ...<Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: onRetry,
                            child: const Text('Replay'),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: TextButton(
                          key: const Key('back_to_levels_button'),
                          onPressed: onBackToLevels,
                          child: const Text('Level Map'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Colors.white54,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
