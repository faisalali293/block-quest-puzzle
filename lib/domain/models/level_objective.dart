import 'package:flutter/foundation.dart';

/// Winning requirement for completing a puzzle stage.
@immutable
sealed class LevelObjective {
  /// Creates a level objective.
  const LevelObjective();

  /// Short label describing the goal in the HUD.
  String get shortLabel => switch (this) {
        ScoreObjective(:final targetScore) => 'Reach $targetScore pts',
        ClearLinesObjective(:final targetLines) =>
          'Clear $targetLines ${targetLines == 1 ? 'line' : 'lines'}',
        CollectGemsObjective(:final targetGems) =>
          'Collect $targetGems ${targetGems == 1 ? 'gem' : 'gems'}',
      };

  /// Numeric target threshold used for progress tracking.
  int get targetValue => switch (this) {
        ScoreObjective(:final targetScore) => targetScore,
        ClearLinesObjective(:final targetLines) => targetLines,
        CollectGemsObjective(:final targetGems) => targetGems,
      };
}

/// Objective requiring the player to reach [targetScore] points.
final class ScoreObjective extends LevelObjective {
  /// Creates a score objective with [targetScore].
  const ScoreObjective(this.targetScore);

  /// Minimum score needed to clear the stage.
  final int targetScore;
}

/// Objective requiring the player to clear [targetLines] rows or columns.
final class ClearLinesObjective extends LevelObjective {
  /// Creates a line-clearing objective with [targetLines].
  const ClearLinesObjective(this.targetLines);

  /// Total rows and columns that must be cleared to win.
  final int targetLines;
}

/// Objective requiring the player to collect [targetGems] embedded gem tiles.
final class CollectGemsObjective extends LevelObjective {
  /// Creates a gem-collection objective with [targetGems].
  const CollectGemsObjective(this.targetGems);

  /// Number of gem tiles that must be cleared from the board.
  final int targetGems;
}
