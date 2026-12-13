import 'dart:math';

import 'package:block_quest/domain/models/block_piece.dart';
import 'package:block_quest/domain/models/board_state.dart';
import 'package:block_quest/domain/models/grid_position.dart';
import 'package:block_quest/domain/use_cases/piece_catalog.dart';
import 'package:block_quest/domain/use_cases/puzzle_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PuzzleEngine', () {
    late PuzzleEngine engine;

    setUp(() {
      engine = PuzzleEngine(random: Random(42));
    });

    test('canPlace validates bounds and occupied cells', () {
      final board = BoardState.empty().withUpdates(<GridPosition, BoardCell>{
        const GridPosition(2, 2): const FilledCell(colorId: BlockColorId.cyan),
      });

      expect(engine.canPlace(board, PieceCatalog.square2, 0, 0), isTrue);
      expect(engine.canPlace(board, PieceCatalog.square2, 7, 7), isFalse);
      expect(engine.canPlace(board, PieceCatalog.square2, 1, 1), isFalse);
    });

    test('placePiece clears simultaneous row and column cross', () {
      final updates = <GridPosition, BoardCell>{};
      for (var col = 0; col < 8; col++) {
        if (col != 3) {
          updates[GridPosition(3, col)] =
              const FilledCell(colorId: BlockColorId.blue);
        }
      }
      for (var row = 0; row < 8; row++) {
        if (row != 3) {
          updates[GridPosition(row, 3)] =
              const FilledCell(colorId: BlockColorId.blue);
        }
      }

      final board = BoardState.empty().withUpdates(updates);
      final preview =
          engine.previewClearLines(board, PieceCatalog.dot, 3, 3);
      expect(preview.rows, equals(<int>{3}));
      expect(preview.cols, equals(<int>{3}));

      final result = engine.placePiece(
        board: board,
        piece: PieceCatalog.dot,
        anchorRow: 3,
        anchorCol: 3,
        currentStreak: 0,
      );

      expect(result.linesClearedCount, equals(2));
      expect(result.nextBoard.occupiedCount, equals(0));
      expect(result.nextStreak, equals(1));
      // 1 cell (10) + 2^2 * 100 (400) = 410
      expect(result.pointsEarned, equals(410));
    });

    test('placePiece collects gems and applies streak bonus', () {
      final updates = <GridPosition, BoardCell>{
        const GridPosition(0, 0): const GemCell(colorId: BlockColorId.amber),
        for (var col = 1; col < 7; col++)
          GridPosition(0, col): const FilledCell(colorId: BlockColorId.cyan),
      };
      final board = BoardState.empty().withUpdates(updates);

      final result = engine.placePiece(
        board: board,
        piece: PieceCatalog.dot,
        anchorRow: 0,
        anchorCol: 7,
        currentStreak: 2,
      );

      expect(result.gemsCollected, equals(1));
      expect(result.nextBoard.remainingGemsCount, equals(0));
      expect(result.nextStreak, equals(3));
      // 10 + 100 + (3-1)*50 + 150 = 360
      expect(result.pointsEarned, equals(360));
    });

    test('armored cell survives first line clear and breaks on second', () {
      final updates = <GridPosition, BoardCell>{
        const GridPosition(4, 0):
            const ArmoredCell(colorId: BlockColorId.cyan, hitsRemaining: 2),
        for (var col = 1; col < 7; col++)
          GridPosition(4, col): const FilledCell(colorId: BlockColorId.blue),
      };
      final board = BoardState.empty().withUpdates(updates);

      final firstClear = engine.placePiece(
        board: board,
        piece: PieceCatalog.dot,
        anchorRow: 4,
        anchorCol: 7,
        currentStreak: 0,
      );

      expect(
        firstClear.nextBoard.cellAt(4, 0),
        equals(const ArmoredCell(colorId: BlockColorId.cyan, hitsRemaining: 1)),
      );
      expect(firstClear.nextBoard.cellAt(4, 7), equals(const EmptyCell()));

      var almostFull = firstClear.nextBoard;
      final fillRest = <GridPosition, BoardCell>{
        for (var col = 1; col < 7; col++)
          GridPosition(4, col): const FilledCell(colorId: BlockColorId.blue),
      };
      almostFull = almostFull.withUpdates(fillRest);

      final secondClear = engine.placePiece(
        board: almostFull,
        piece: PieceCatalog.dot,
        anchorRow: 4,
        anchorCol: 7,
        currentStreak: 0,
      );

      expect(secondClear.nextBoard.cellAt(4, 0), equals(const EmptyCell()));
    });

    test('dealTray guarantees at least one valid move if board has space', () {
      // Leave only a single 1x1 cell open at (7, 7).
      final updates = <GridPosition, BoardCell>{
        for (var r = 0; r < 8; r++)
          for (var c = 0; c < 8; c++)
            if (r != 7 || c != 7)
              GridPosition(r, c): const FilledCell(colorId: BlockColorId.rose),
      };
      final board = BoardState.empty().withUpdates(updates);

      final dealt = engine.dealTray(
        board: board,
        allowedPieceIds: <String>['square3', 'bar5_h', 'dot'],
      );

      expect(dealt.length, equals(3));
      expect(engine.hasAnyValidMove(board, dealt), isTrue);
    });

    test('hasAnyValidMove returns false when tray pieces cannot fit', () {
      final updates = <GridPosition, BoardCell>{
        for (var r = 0; r < 8; r++)
          for (var c = 0; c < 8; c++)
            if ((r + c).isOdd)
              GridPosition(r, c): const FilledCell(colorId: BlockColorId.blue),
      };
      final checkerboard = BoardState.empty().withUpdates(updates);

      expect(
        engine.hasAnyValidMove(
          checkerboard,
          <BlockPiece?>[PieceCatalog.dominoH, PieceCatalog.square2, null],
        ),
        isFalse,
      );
    });
  });
}
