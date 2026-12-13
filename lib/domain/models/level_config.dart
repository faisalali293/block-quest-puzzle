import 'package:flutter/foundation.dart';

import 'board_state.dart';
import 'grid_position.dart';
import 'level_objective.dart';

/// Relative challenge rating displayed on level cards.
enum LevelDifficulty {
  /// Introductory difficulty.
  easy,

  /// Balanced puzzle challenge.
  medium,

  /// Strategic board management challenge.
  hard,

  /// Late-game master stage.
  expert,
}

/// Immutable blueprint describing a playable puzzle level.
@immutable
class LevelConfig {
  /// Creates a puzzle level configuration.
  const LevelConfig({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.chapterName,
    required this.difficulty,
    required this.objective,
    required this.threeStarMaxMoves,
    required this.twoStarMaxMoves,
    required this.allowedPieceIds,
    this.gridSize = 8,
    this.initialCells = const <GridPosition, BoardCell>{},
  });

  /// One-based stage number.
  final int number;

  /// Display title of the stage.
  final String title;

  /// Short hint or flavor description shown before and during play.
  final String subtitle;

  /// Chapter grouping displayed in the level selector.
  final String chapterName;

  /// Difficulty badge shown on the stage card.
  final LevelDifficulty difficulty;

  /// Winning condition required to complete this stage.
  final LevelObjective objective;

  /// Maximum moves allowed to earn a 3-star rating.
  final int threeStarMaxMoves;

  /// Maximum moves allowed to earn at least a 2-star rating.
  final int twoStarMaxMoves;

  /// Pool of piece catalog IDs eligible for dealing in this level.
  final List<String> allowedPieceIds;

  /// Width and height of the square puzzle board in cells.
  final int gridSize;

  /// Pre-placed tiles populated on the board when starting this level.
  final Map<GridPosition, BoardCell> initialCells;

  /// Builds a fresh initial [BoardState] with [initialCells] populated.
  BoardState createInitialBoard() {
    return BoardState.empty(rows: gridSize, cols: gridSize)
        .withUpdates(initialCells);
  }

  /// Calculates the earned star rating (1 to 3) from [movesUsed].
  int calculateStars(int movesUsed) {
    if (movesUsed <= threeStarMaxMoves) {
      return 3;
    }
    if (movesUsed <= twoStarMaxMoves) {
      return 2;
    }
    return 1;
  }
}
