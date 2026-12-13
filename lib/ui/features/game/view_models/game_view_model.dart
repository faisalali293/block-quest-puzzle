import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../../../../data/repositories/level_repository.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/block_piece.dart';
import '../../../../domain/models/board_state.dart';
import '../../../../domain/models/grid_position.dart';
import '../../../../domain/models/level_config.dart';
import '../../../../domain/models/level_objective.dart';
import '../../../../domain/use_cases/puzzle_engine.dart';

/// Tactile feedback events emitted during puzzle interactions.
enum GameHapticEvent {
  /// Subtle snap tick when hovering over a new valid placement.
  snap,

  /// Light impact when placing a block piece.
  place,

  /// Stronger impact when clearing one or more lines.
  lineClear,

  /// Celebration impact when completing a level.
  win,

  /// Warning impact when no moves remain.
  fail,
}

/// Callback invoked when the ViewModel triggers tactile feedback.
typedef GameHapticCallback = void Function(GameHapticEvent event);

/// Current lifecycle status of an active puzzle run.
@immutable
sealed class GameStatus {
  /// Creates a game status.
  const GameStatus();
}

/// Player can continue placing pieces on the board.
final class PlayingStatus extends GameStatus {
  /// Creates an active playing status.
  const PlayingStatus();
}

/// Player satisfied the stage objective and won [starsEarned] stars.
final class WonStatus extends GameStatus {
  /// Creates a victory status with [starsEarned].
  const WonStatus(this.starsEarned);

  /// Star rating (`1` to `3`) earned on this run.
  final int starsEarned;
}

/// No remaining piece in the tray can fit anywhere on the board.
final class OutOfMovesStatus extends GameStatus {
  /// Creates an out-of-moves failure status.
  const OutOfMovesStatus();
}

/// Transient pointer state while dragging a tray piece over the screen.
@immutable
class ActiveDragState {
  /// Creates an active drag state snapshot.
  const ActiveDragState({
    required this.trayIndex,
    required this.piece,
    required this.pieceTopLeftGlobal,
    required this.cellSize,
    required this.hoverAnchor,
    required this.clearPreview,
  });

  /// Index (`0` to `2`) of the tray slot currently being dragged.
  final int trayIndex;

  /// Block piece being dragged.
  final BlockPiece piece;

  /// Top-left global coordinate of the floating piece visual.
  final Offset pieceTopLeftGlobal;

  /// Board cell side length used to scale the floating piece.
  final double cellSize;

  /// Valid snapped anchor cell on the board, or `null` if placement is invalid.
  final GridPosition? hoverAnchor;

  /// Lines that will clear if dropped at [hoverAnchor].
  final ClearPreview clearPreview;
}

/// ViewModel managing puzzle board state, piece tray, drag-drop, and scoring.
class GameViewModel extends ChangeNotifier {
  /// Creates a game ViewModel starting on [initialLevel].
  GameViewModel({
    required LevelConfig initialLevel,
    required LevelRepository levelRepository,
    required ProgressRepository progressRepository,
    PuzzleEngine? engine,
    GameHapticCallback? onHaptic,
  })  : _currentLevel = initialLevel,
        _levelRepository = levelRepository,
        _progressRepository = progressRepository,
        _engine = engine ?? PuzzleEngine(),
        _onHaptic = onHaptic,
        _board = initialLevel.createInitialBoard() {
    _tray = _engine.dealTray(
      board: _board,
      allowedPieceIds: _currentLevel.allowedPieceIds,
    );
  }

  final LevelRepository _levelRepository;
  final ProgressRepository _progressRepository;
  final PuzzleEngine _engine;
  final GameHapticCallback? _onHaptic;

  LevelConfig _currentLevel;
  BoardState _board;
  late List<BlockPiece?> _tray;
  int _score = 0;
  int _linesCleared = 0;
  int _gemsCollected = 0;
  int _movesUsed = 0;
  int _streak = 0;
  GameStatus _status = const PlayingStatus();
  int? _selectedTrayIndex;
  ActiveDragState? _activeDrag;
  GridPosition? _hoverPreviewAnchor;
  ClearPreview _hoverClearPreview = ClearPreview.none;
  Set<GridPosition> _recentClearedPositions = const <GridPosition>{};
  String? _comboBannerText;
  Timer? _flashTimer;
  bool _disposed = false;

  /// Currently loaded stage configuration.
  LevelConfig get currentLevel => _currentLevel;

  /// Next stage in the campaign, or `null` on the final level.
  LevelConfig? get nextLevel =>
      _levelRepository.getLevel(_currentLevel.number + 1);

  /// Current board grid state.
  BoardState get board => _board;

  /// Current 3-slot tray of available pieces.
  List<BlockPiece?> get tray => List<BlockPiece?>.unmodifiable(_tray);

  /// Total score accumulated during this run.
  int get score => _score;

  /// Total rows and columns cleared during this run.
  int get linesCleared => _linesCleared;

  /// Number of gem tiles collected during this run.
  int get gemsCollected => _gemsCollected;

  /// Number of piece placements made during this run.
  int get movesUsed => _movesUsed;

  /// Current consecutive-clear combo streak.
  int get streak => _streak;

  /// Whether the game is playing, won, or out of moves.
  GameStatus get status => _status;

  /// Currently tap-selected tray slot index, or `null`.
  int? get selectedTrayIndex => _selectedTrayIndex;

  /// Currently tap-selected piece, or `null`.
  BlockPiece? get selectedPiece {
    final index = _selectedTrayIndex;
    if (index == null || index < 0 || index >= _tray.length) {
      return null;
    }
    return _tray[index];
  }

  /// Active drag overlay state while a piece is dragged, or `null`.
  ActiveDragState? get activeDrag => _activeDrag;

  /// Active ghost anchor cell from either drag or hover selection.
  GridPosition? get activeGhostAnchor =>
      _activeDrag?.hoverAnchor ?? _hoverPreviewAnchor;

  /// Active ghost piece from either drag or tap selection.
  BlockPiece? get activeGhostPiece => _activeDrag?.piece ?? selectedPiece;

  /// Preview of lines that would clear at [activeGhostAnchor].
  ClearPreview get activeClearPreview =>
      _activeDrag?.clearPreview ?? _hoverClearPreview;

  /// Cells cleared on the most recent move for transient visual feedback.
  Set<GridPosition> get recentClearedPositions => _recentClearedPositions;

  /// Optional celebratory combo text shown briefly after line clears.
  String? get comboBannerText => _comboBannerText;

  /// Current numeric value toward [LevelConfig.objective].
  int get objectiveProgressCurrent => _engine.objectiveProgressValue(
        objective: _currentLevel.objective,
        score: _score,
        totalLinesCleared: _linesCleared,
        gemsCollected: _gemsCollected,
      );

  /// Normalized (`0.0` to `1.0`) progress toward [LevelConfig.objective].
  double get objectiveProgressRatio {
    final target = _currentLevel.objective.targetValue;
    if (target <= 0) {
      return 1.0;
    }
    return (objectiveProgressCurrent / target).clamp(0.0, 1.0);
  }

  /// Formatted HUD progress string matching the active [LevelObjective].
  String get objectiveProgressLabel => switch (_currentLevel.objective) {
        ScoreObjective(:final targetScore) => '$_score / $targetScore pts',
        ClearLinesObjective(:final targetLines) =>
          '$_linesCleared / $targetLines lines',
        CollectGemsObjective(:final targetGems) =>
          '$_gemsCollected / $targetGems gems',
      };

  /// Starts or switches to [level], resetting all board and run metrics.
  void startLevel(LevelConfig level) {
    _cancelFlashTimer();
    _currentLevel = level;
    _board = level.createInitialBoard();
    _score = 0;
    _linesCleared = 0;
    _gemsCollected = 0;
    _movesUsed = 0;
    _streak = 0;
    _status = const PlayingStatus();
    _selectedTrayIndex = null;
    _activeDrag = null;
    _hoverPreviewAnchor = null;
    _hoverClearPreview = ClearPreview.none;
    _recentClearedPositions = const <GridPosition>{};
    _comboBannerText = null;
    _tray = _engine.dealTray(
      board: _board,
      allowedPieceIds: _currentLevel.allowedPieceIds,
    );
    notifyListeners();
  }

  /// Resets the current stage back to its initial board.
  void restartLevel() => startLevel(_currentLevel);

  /// Advances to the next campaign level if available, returning whether started.
  bool goToNextLevel() {
    final next = nextLevel;
    if (next == null) {
      return false;
    }
    startLevel(next);
    return true;
  }

  /// Toggles tap-selection of tray slot [index].
  void selectTraySlot(int index) {
    if (_status is! PlayingStatus || index < 0 || index >= _tray.length) {
      return;
    }
    if (_tray[index] == null) {
      return;
    }
    _selectedTrayIndex = _selectedTrayIndex == index ? null : index;
    _hoverPreviewAnchor = null;
    _hoverClearPreview = ClearPreview.none;
    _onHaptic?.call(GameHapticEvent.snap);
    notifyListeners();
  }

  /// Updates the hover preview anchor when pointing at [anchor] with a selected piece.
  void updateHoverPreview(GridPosition? anchor) {
    final piece = selectedPiece;
    if (piece == null || anchor == null || _status is! PlayingStatus) {
      if (_hoverPreviewAnchor != null) {
        _hoverPreviewAnchor = null;
        _hoverClearPreview = ClearPreview.none;
        notifyListeners();
      }
      return;
    }

    if (_engine.canPlace(_board, piece, anchor.row, anchor.col)) {
      final preview =
          _engine.previewClearLines(_board, piece, anchor.row, anchor.col);
      if (_hoverPreviewAnchor != anchor) {
        _hoverPreviewAnchor = anchor;
        _hoverClearPreview = preview;
        notifyListeners();
      }
    } else if (_hoverPreviewAnchor != null) {
      _hoverPreviewAnchor = null;
      _hoverClearPreview = ClearPreview.none;
      notifyListeners();
    }
  }

  /// Begins dragging the piece in [trayIndex] from [pointerGlobal].
  void startDrag({
    required int trayIndex,
    required Offset pointerGlobal,
    required Rect? boardGlobalRect,
  }) {
    if (_status is! PlayingStatus ||
        trayIndex < 0 ||
        trayIndex >= _tray.length) {
      return;
    }
    final piece = _tray[trayIndex];
    if (piece == null) {
      return;
    }
    _selectedTrayIndex = null;
    _hoverPreviewAnchor = null;
    _hoverClearPreview = ClearPreview.none;
    _activeDrag = _computeDragState(
      trayIndex: trayIndex,
      piece: piece,
      pointerGlobal: pointerGlobal,
      boardGlobalRect: boardGlobalRect,
    );
    notifyListeners();
  }

  /// Updates the active drag visual and snapped board preview from [pointerGlobal].
  void updateDrag({
    required Offset pointerGlobal,
    required Rect? boardGlobalRect,
  }) {
    final current = _activeDrag;
    if (current == null || _status is! PlayingStatus) {
      return;
    }
    final nextDrag = _computeDragState(
      trayIndex: current.trayIndex,
      piece: current.piece,
      pointerGlobal: pointerGlobal,
      boardGlobalRect: boardGlobalRect,
    );
    if (nextDrag.hoverAnchor != null &&
        nextDrag.hoverAnchor != current.hoverAnchor) {
      _onHaptic?.call(GameHapticEvent.snap);
    }
    _activeDrag = nextDrag;
    notifyListeners();
  }

  /// Attempts to place the currently dragged piece if snapped to a valid cell.
  Future<bool> endDrag() async {
    final current = _activeDrag;
    if (current == null) {
      return false;
    }
    final anchor = current.hoverAnchor;
    final trayIndex = current.trayIndex;
    _activeDrag = null;
    if (anchor == null) {
      notifyListeners();
      return false;
    }
    return placeTrayPieceAt(trayIndex, anchor);
  }

  /// Cancels an active drag operation without placing the piece.
  void cancelDrag() {
    if (_activeDrag == null) {
      return;
    }
    _activeDrag = null;
    notifyListeners();
  }

  /// Attempts to place the currently tap-selected piece at [anchor].
  Future<bool> placeSelectedAt(GridPosition anchor) async {
    final index = _selectedTrayIndex;
    if (index == null) {
      return false;
    }
    return placeTrayPieceAt(index, anchor);
  }

  /// Places the piece at [trayIndex] anchored at [anchor] if legal.
  Future<bool> placeTrayPieceAt(int trayIndex, GridPosition anchor) async {
    if (_status is! PlayingStatus ||
        trayIndex < 0 ||
        trayIndex >= _tray.length) {
      return false;
    }
    final piece = _tray[trayIndex];
    if (piece == null || !_engine.canPlace(_board, piece, anchor.row, anchor.col)) {
      return false;
    }

    final result = _engine.placePiece(
      board: _board,
      piece: piece,
      anchorRow: anchor.row,
      anchorCol: anchor.col,
      currentStreak: _streak,
    );

    _board = result.nextBoard;
    _score += result.pointsEarned;
    _linesCleared += result.linesClearedCount;
    _gemsCollected += result.gemsCollected;
    _movesUsed += 1;
    _streak = result.nextStreak;
    _selectedTrayIndex = null;
    _hoverPreviewAnchor = null;
    _hoverClearPreview = ClearPreview.none;

    final updatedTray = List<BlockPiece?>.of(_tray);
    updatedTray[trayIndex] = null;
    if (updatedTray.every((slot) => slot == null)) {
      _tray = _engine.dealTray(
        board: _board,
        allowedPieceIds: _currentLevel.allowedPieceIds,
      );
    } else {
      _tray = updatedTray;
    }

    _scheduleFlashFeedback(result);

    if (_engine.isObjectiveComplete(
      objective: _currentLevel.objective,
      score: _score,
      totalLinesCleared: _linesCleared,
      gemsCollected: _gemsCollected,
    )) {
      final stars = _currentLevel.calculateStars(_movesUsed);
      _status = WonStatus(stars);
      _onHaptic?.call(GameHapticEvent.win);
      notifyListeners();
      await _progressRepository.recordLevelWin(
        levelNumber: _currentLevel.number,
        starsEarned: stars,
        score: _score,
        movesUsed: _movesUsed,
      );
      return true;
    }

    if (!_engine.hasAnyValidMove(_board, _tray)) {
      _status = const OutOfMovesStatus();
      _onHaptic?.call(GameHapticEvent.fail);
      notifyListeners();
      return true;
    }

    if (result.linesClearedCount > 0) {
      _onHaptic?.call(GameHapticEvent.lineClear);
    } else {
      _onHaptic?.call(GameHapticEvent.place);
    }
    notifyListeners();
    return true;
  }

  ActiveDragState _computeDragState({
    required int trayIndex,
    required BlockPiece piece,
    required Offset pointerGlobal,
    required Rect? boardGlobalRect,
  }) {
    final cellSize = boardGlobalRect != null
        ? boardGlobalRect.width / _board.cols
        : 36.0;
    final dragLift = math.max(56.0, cellSize * 1.45);
    final pieceWidthPx = piece.width * cellSize;
    final pieceHeightPx = piece.height * cellSize;
    final topLeft = Offset(
      pointerGlobal.dx - (pieceWidthPx / 2),
      pointerGlobal.dy - dragLift - pieceHeightPx,
    );

    GridPosition? anchor;
    var preview = ClearPreview.none;
    if (boardGlobalRect != null && cellSize > 0) {
      final local = topLeft - boardGlobalRect.topLeft;
      final candidateCol = (local.dx / cellSize).round();
      final candidateRow = (local.dy / cellSize).round();
      if (_engine.canPlace(_board, piece, candidateRow, candidateCol)) {
        anchor = GridPosition(candidateRow, candidateCol);
        preview = _engine.previewClearLines(
          _board,
          piece,
          candidateRow,
          candidateCol,
        );
      }
    }

    return ActiveDragState(
      trayIndex: trayIndex,
      piece: piece,
      pieceTopLeftGlobal: topLeft,
      cellSize: cellSize,
      hoverAnchor: anchor,
      clearPreview: preview,
    );
  }

  void _scheduleFlashFeedback(PlacementResult result) {
    _cancelFlashTimer();
    if (result.linesClearedCount == 0 && result.gemsCollected == 0) {
      _recentClearedPositions = const <GridPosition>{};
      _comboBannerText = null;
      return;
    }

    _recentClearedPositions = result.clearedPositions;
    _comboBannerText = _buildBannerText(result);
    _flashTimer = Timer(const Duration(milliseconds: 520), () {
      if (_disposed) {
        return;
      }
      _recentClearedPositions = const <GridPosition>{};
      _comboBannerText = null;
      notifyListeners();
    });
  }

  String _buildBannerText(PlacementResult result) {
    final lines = result.linesClearedCount;
    final base = switch (lines) {
      >= 4 => 'MEGA CLEAR!',
      3 => 'TRIPLE CLEAR!',
      2 => 'DOUBLE CLEAR!',
      1 => 'LINE CLEAR!',
      _ => 'NICE!',
    };
    if (result.nextStreak > 1) {
      return '$base STREAK x${result.nextStreak}  +${result.pointsEarned}';
    }
    return '$base  +${result.pointsEarned}';
  }

  void _cancelFlashTimer() {
    _flashTimer?.cancel();
    _flashTimer = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelFlashTimer();
    super.dispose();
  }
}
