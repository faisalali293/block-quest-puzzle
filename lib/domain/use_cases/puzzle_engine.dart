import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/block_piece.dart';
import '../models/board_state.dart';
import '../models/grid_position.dart';
import '../models/level_objective.dart';
import 'piece_catalog.dart';

/// Preview of rows and columns that will clear if a piece is placed.
@immutable
class ClearPreview {
  /// Creates a line-clear preview for [rows] and [cols].
  const ClearPreview({
    this.rows = const <int>{},
    this.cols = const <int>{},
  });

  /// Empty preview when no line clears are triggered.
  static const ClearPreview none = ClearPreview();

  /// Row indices that would complete upon placement.
  final Set<int> rows;

  /// Column indices that would complete upon placement.
  final Set<int> cols;

  /// Total number of lines that would be cleared.
  int get totalLines => rows.length + cols.length;

  /// Whether placing the piece clears at least one row or column.
  bool get hasClears => rows.isNotEmpty || cols.isNotEmpty;
}

/// Outcome returned after placing a piece onto the puzzle board.
@immutable
class PlacementResult {
  /// Creates a placement outcome.
  const PlacementResult({
    required this.nextBoard,
    required this.clearedRows,
    required this.clearedCols,
    required this.clearedPositions,
    required this.gemsCollected,
    required this.pointsEarned,
    required this.nextStreak,
  });

  /// Updated board state after placing the piece and resolving line clears.
  final BoardState nextBoard;

  /// Indices of rows completed by this move.
  final Set<int> clearedRows;

  /// Indices of columns completed by this move.
  final Set<int> clearedCols;

  /// Board coordinates affected by line clearing on this move.
  final Set<GridPosition> clearedPositions;

  /// Number of [GemCell] tiles collected during this move.
  final int gemsCollected;

  /// Total points awarded by this move including combo and gem bonuses.
  final int pointsEarned;

  /// Updated consecutive-clear combo streak count.
  final int nextStreak;

  /// Total number of rows and columns cleared by this move.
  int get linesClearedCount => clearedRows.length + clearedCols.length;
}

/// Pure domain engine handling block placement, line clearing, and move checks.
class PuzzleEngine {
  /// Creates a puzzle engine using an optional [random] generator.
  PuzzleEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// Whether [piece] can legally be anchored at `(anchorRow, anchorCol)` on [board].
  bool canPlace(
    BoardState board,
    BlockPiece piece,
    int anchorRow,
    int anchorCol,
  ) {
    for (final offset in piece.offsets) {
      final row = anchorRow + offset.row;
      final col = anchorCol + offset.col;
      if (!board.isInside(row, col)) {
        return false;
      }
      if (!board.cellAt(row, col).isEmpty) {
        return false;
      }
    }
    return true;
  }

  /// Whether [piece] fits in at least one valid position on [board].
  bool hasValidPlacement(BoardState board, BlockPiece piece) {
    final maxAnchorRow = board.rows - piece.height;
    final maxAnchorCol = board.cols - piece.width;
    if (maxAnchorRow < 0 || maxAnchorCol < 0) {
      return false;
    }

    for (var row = 0; row <= maxAnchorRow; row++) {
      for (var col = 0; col <= maxAnchorCol; col++) {
        if (canPlace(board, piece, row, col)) {
          return true;
        }
      }
    }
    return false;
  }

  /// Whether at least one non-null piece in [tray] can be placed on [board].
  bool hasAnyValidMove(BoardState board, List<BlockPiece?> tray) {
    for (final piece in tray) {
      if (piece != null && hasValidPlacement(board, piece)) {
        return true;
      }
    }
    return false;
  }

  /// Computes which rows and columns would clear if [piece] is placed at `(anchorRow, anchorCol)`.
  ClearPreview previewClearLines(
    BoardState board,
    BlockPiece piece,
    int anchorRow,
    int anchorCol,
  ) {
    if (!canPlace(board, piece, anchorRow, anchorCol)) {
      return ClearPreview.none;
    }

    final covered = <GridPosition>{
      for (final offset in piece.offsets)
        GridPosition(anchorRow + offset.row, anchorCol + offset.col),
    };

    final completedRows = <int>{};
    for (var row = 0; row < board.rows; row++) {
      var full = true;
      for (var col = 0; col < board.cols; col++) {
        if (board.cellAt(row, col).isEmpty &&
            !covered.contains(GridPosition(row, col))) {
          full = false;
          break;
        }
      }
      if (full) {
        completedRows.add(row);
      }
    }

    final completedCols = <int>{};
    for (var col = 0; col < board.cols; col++) {
      var full = true;
      for (var row = 0; row < board.rows; row++) {
        if (board.cellAt(row, col).isEmpty &&
            !covered.contains(GridPosition(row, col))) {
          full = false;
          break;
        }
      }
      if (full) {
        completedCols.add(col);
      }
    }

    return ClearPreview(rows: completedRows, cols: completedCols);
  }

  /// Places [piece] at `(anchorRow, anchorCol)` on [board] and resolves clears.
  ///
  /// Throws an [ArgumentError] if the placement is invalid.
  PlacementResult placePiece({
    required BoardState board,
    required BlockPiece piece,
    required int anchorRow,
    required int anchorCol,
    required int currentStreak,
  }) {
    if (!canPlace(board, piece, anchorRow, anchorCol)) {
      throw ArgumentError(
        'Cannot place piece ${piece.id} at ($anchorRow, $anchorCol).',
      );
    }

    final placedUpdates = <GridPosition, BoardCell>{
      for (final offset in piece.offsets)
        GridPosition(anchorRow + offset.row, anchorCol + offset.col):
            FilledCell(colorId: piece.colorId),
    };
    final boardAfterPlace = board.withUpdates(placedUpdates);

    final completedRows = <int>{};
    for (var row = 0; row < boardAfterPlace.rows; row++) {
      var full = true;
      for (var col = 0; col < boardAfterPlace.cols; col++) {
        if (boardAfterPlace.cellAt(row, col).isEmpty) {
          full = false;
          break;
        }
      }
      if (full) {
        completedRows.add(row);
      }
    }

    final completedCols = <int>{};
    for (var col = 0; col < boardAfterPlace.cols; col++) {
      var full = true;
      for (var row = 0; row < boardAfterPlace.rows; row++) {
        if (boardAfterPlace.cellAt(row, col).isEmpty) {
          full = false;
          break;
        }
      }
      if (full) {
        completedCols.add(col);
      }
    }

    final clearedPositions = <GridPosition>{};
    for (final row in completedRows) {
      for (var col = 0; col < boardAfterPlace.cols; col++) {
        clearedPositions.add(GridPosition(row, col));
      }
    }
    for (final col in completedCols) {
      for (var row = 0; row < boardAfterPlace.rows; row++) {
        clearedPositions.add(GridPosition(row, col));
      }
    }

    var gemsCollected = 0;
    final clearUpdates = <GridPosition, BoardCell>{};
    for (final pos in clearedPositions) {
      final cell = boardAfterPlace.cellAt(pos.row, pos.col);
      switch (cell) {
        case GemCell():
          gemsCollected++;
          clearUpdates[pos] = const EmptyCell();
        case ArmoredCell(:final colorId, :final hitsRemaining):
          if (hitsRemaining > 1) {
            clearUpdates[pos] = ArmoredCell(
              colorId: colorId,
              hitsRemaining: hitsRemaining - 1,
            );
          } else {
            clearUpdates[pos] = const EmptyCell();
          }
        case FilledCell():
          clearUpdates[pos] = const EmptyCell();
        case EmptyCell():
          break;
      }
    }

    final nextBoard = boardAfterPlace.withUpdates(clearUpdates);
    final linesCleared = completedRows.length + completedCols.length;
    final nextStreak = linesCleared > 0 ? currentStreak + 1 : 0;

    final placementPoints = piece.cellCount * 10;
    final lineBonus = linesCleared * linesCleared * 100;
    final streakBonus =
        linesCleared > 0 && nextStreak > 1 ? (nextStreak - 1) * 50 : 0;
    final gemBonus = gemsCollected * 150;
    final pointsEarned = placementPoints + lineBonus + streakBonus + gemBonus;

    return PlacementResult(
      nextBoard: nextBoard,
      clearedRows: completedRows,
      clearedCols: completedCols,
      clearedPositions: clearedPositions,
      gemsCollected: gemsCollected,
      pointsEarned: pointsEarned,
      nextStreak: nextStreak,
    );
  }

  /// Deals three pieces from [allowedPieceIds] biased toward keeping a valid move on [board].
  List<BlockPiece?> dealTray({
    required BoardState board,
    required List<String> allowedPieceIds,
  }) {
    if (allowedPieceIds.isEmpty) {
      return <BlockPiece?>[null, null, null];
    }

    final pool = allowedPieceIds.map(PieceCatalog.requireById).toList();
    final dealt = List<BlockPiece?>.generate(
      3,
      (_) => pool[_random.nextInt(pool.length)],
    );

    if (!hasAnyValidMove(board, dealt)) {
      final fitting = pool
          .where((piece) => hasValidPlacement(board, piece))
          .toList(growable: false);
      if (fitting.isNotEmpty) {
        dealt[0] = fitting[_random.nextInt(fitting.length)];
      }
    }

    return dealt;
  }

  /// Computes numeric progress for [objective] from current run stats.
  int objectiveProgressValue({
    required LevelObjective objective,
    required int score,
    required int totalLinesCleared,
    required int gemsCollected,
  }) {
    return switch (objective) {
      ScoreObjective() => score,
      ClearLinesObjective() => totalLinesCleared,
      CollectGemsObjective() => gemsCollected,
    };
  }

  /// Whether [objective] has been satisfied by the current run stats.
  bool isObjectiveComplete({
    required LevelObjective objective,
    required int score,
    required int totalLinesCleared,
    required int gemsCollected,
  }) {
    return switch (objective) {
      ScoreObjective(:final targetScore) => score >= targetScore,
      ClearLinesObjective(:final targetLines) =>
        totalLinesCleared >= targetLines,
      CollectGemsObjective(:final targetGems) => gemsCollected >= targetGems,
    };
  }
}
