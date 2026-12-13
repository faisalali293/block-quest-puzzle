import 'package:block_quest/data/repositories/level_repository.dart';
import 'package:block_quest/domain/models/board_state.dart';
import 'package:block_quest/domain/models/level_objective.dart';
import 'package:block_quest/domain/use_cases/piece_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LevelRepository', () {
    const repository = LevelRepository();

    test('contains 15 valid sequential levels with verifiable goals', () {
      final levels = repository.getAllLevels();
      expect(levels.length, equals(15));

      for (var index = 0; index < levels.length; index++) {
        final level = levels[index];
        expect(level.number, equals(index + 1));
        expect(level.allowedPieceIds, isNotEmpty);
        expect(level.threeStarMaxMoves, lessThanOrEqualTo(level.twoStarMaxMoves));

        for (final pieceId in level.allowedPieceIds) {
          expect(PieceCatalog.byId.containsKey(pieceId), isTrue);
        }

        for (final pos in level.initialCells.keys) {
          expect(pos.row, inInclusiveRange(0, level.gridSize - 1));
          expect(pos.col, inInclusiveRange(0, level.gridSize - 1));
        }

        if (level.objective case CollectGemsObjective(:final targetGems)) {
          final initialGems = level.initialCells.values
              .whereType<GemCell>()
              .length;
          expect(initialGems, greaterThanOrEqualTo(targetGems));
        }
      }
    });

    test('getLevel returns null for out-of-range stage numbers', () {
      expect(repository.getLevel(0), isNull);
      expect(repository.getLevel(16), isNull);
      expect(repository.getLevel(1), isNotNull);
    });
  });
}
