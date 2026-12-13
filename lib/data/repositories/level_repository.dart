import '../../domain/models/block_piece.dart';
import '../../domain/models/board_state.dart';
import '../../domain/models/grid_position.dart';
import '../../domain/models/level_config.dart';
import '../../domain/models/level_objective.dart';
import '../../domain/use_cases/piece_catalog.dart';

/// Repository supplying the handcrafted campaign of puzzle stages.
class LevelRepository {
  /// Creates a level repository.
  const LevelRepository();

  static final List<LevelConfig> _levels = <LevelConfig>[
    const LevelConfig(
      number: 1,
      title: 'First Spark',
      subtitle: 'Fill any full row or column to clear blocks.',
      chapterName: 'Chapter 1: Foundations',
      difficulty: LevelDifficulty.easy,
      objective: ClearLinesObjective(2),
      threeStarMaxMoves: 8,
      twoStarMaxMoves: 12,
      allowedPieceIds: PieceCatalog.starterPool,
    ),
    LevelConfig(
      number: 2,
      title: 'Corner Builder',
      subtitle: 'Bridge the starter corners to earn 350 points.',
      chapterName: 'Chapter 1: Foundations',
      difficulty: LevelDifficulty.easy,
      objective: const ScoreObjective(350),
      threeStarMaxMoves: 9,
      twoStarMaxMoves: 14,
      allowedPieceIds: PieceCatalog.starterPool,
      initialCells: <GridPosition, BoardCell>{
        const GridPosition(0, 0): const FilledCell(colorId: BlockColorId.blue),
        const GridPosition(0, 1): const FilledCell(colorId: BlockColorId.blue),
        const GridPosition(1, 0): const FilledCell(colorId: BlockColorId.blue),
        const GridPosition(7, 7): const FilledCell(colorId: BlockColorId.cyan),
        const GridPosition(7, 6): const FilledCell(colorId: BlockColorId.cyan),
        const GridPosition(6, 7): const FilledCell(colorId: BlockColorId.cyan),
      },
    ),
    LevelConfig(
      number: 3,
      title: 'Bridge the Gap',
      subtitle: 'Complete the nearly-full center lanes for quick combos!',
      chapterName: 'Chapter 1: Foundations',
      difficulty: LevelDifficulty.easy,
      objective: const ClearLinesObjective(4),
      threeStarMaxMoves: 10,
      twoStarMaxMoves: 15,
      allowedPieceIds: PieceCatalog.starterPool,
      initialCells: <GridPosition, BoardCell>{
        for (final col in <int>[0, 1, 2, 5, 6, 7]) ...<GridPosition, BoardCell>{
          GridPosition(3, col):
              const FilledCell(colorId: BlockColorId.emerald),
          GridPosition(4, col):
              const FilledCell(colorId: BlockColorId.emerald),
        },
      },
    ),
    LevelConfig(
      number: 4,
      title: 'Crossroads',
      subtitle: 'Trigger multi-line combos around the central cross.',
      chapterName: 'Chapter 1: Foundations',
      difficulty: LevelDifficulty.medium,
      objective: const ScoreObjective(650),
      threeStarMaxMoves: 12,
      twoStarMaxMoves: 18,
      allowedPieceIds: PieceCatalog.standardPool,
      initialCells: <GridPosition, BoardCell>{
        const GridPosition(0, 3): const FilledCell(colorId: BlockColorId.amber),
        const GridPosition(0, 4): const FilledCell(colorId: BlockColorId.amber),
        const GridPosition(7, 3): const FilledCell(colorId: BlockColorId.amber),
        const GridPosition(7, 4): const FilledCell(colorId: BlockColorId.amber),
        const GridPosition(3, 0):
            const FilledCell(colorId: BlockColorId.violet),
        const GridPosition(4, 0):
            const FilledCell(colorId: BlockColorId.violet),
        const GridPosition(3, 7):
            const FilledCell(colorId: BlockColorId.violet),
        const GridPosition(4, 7):
            const FilledCell(colorId: BlockColorId.violet),
      },
    ),
    LevelConfig(
      number: 5,
      title: 'Twin Pillars',
      subtitle: 'Clear 6 lines while managing both side pillars.',
      chapterName: 'Chapter 1: Foundations',
      difficulty: LevelDifficulty.medium,
      objective: const ClearLinesObjective(6),
      threeStarMaxMoves: 14,
      twoStarMaxMoves: 20,
      allowedPieceIds: PieceCatalog.standardPool,
      initialCells: <GridPosition, BoardCell>{
        for (final row in <int>[1, 2, 5, 6]) ...<GridPosition, BoardCell>{
          GridPosition(row, 1): const FilledCell(colorId: BlockColorId.rose),
          GridPosition(row, 6): const FilledCell(colorId: BlockColorId.rose),
        },
      },
    ),
    LevelConfig(
      number: 6,
      title: 'Twin Crystals',
      subtitle: 'Clear the rows or columns containing both gems.',
      chapterName: 'Chapter 2: Gem Hunt',
      difficulty: LevelDifficulty.easy,
      objective: const CollectGemsObjective(2),
      threeStarMaxMoves: 9,
      twoStarMaxMoves: 14,
      allowedPieceIds: PieceCatalog.standardPool,
      initialCells: <GridPosition, BoardCell>{
        const GridPosition(2, 2): const GemCell(colorId: BlockColorId.cyan),
        const GridPosition(2, 1): const FilledCell(colorId: BlockColorId.blue),
        const GridPosition(2, 3): const FilledCell(colorId: BlockColorId.blue),
        const GridPosition(5, 5): const GemCell(colorId: BlockColorId.amber),
        const GridPosition(5, 4):
            const FilledCell(colorId: BlockColorId.violet),
        const GridPosition(5, 6):
            const FilledCell(colorId: BlockColorId.violet),
      },
    ),
    LevelConfig(
      number: 7,
      title: 'Four Quadrants',
      subtitle: 'Collect all 4 gems tucked near the four corners.',
      chapterName: 'Chapter 2: Gem Hunt',
      difficulty: LevelDifficulty.medium,
      objective: const CollectGemsObjective(4),
      threeStarMaxMoves: 14,
      twoStarMaxMoves: 20,
      allowedPieceIds: PieceCatalog.standardPool,
      initialCells: <GridPosition, BoardCell>{
        const GridPosition(1, 1): const GemCell(colorId: BlockColorId.cyan),
        const GridPosition(1, 6): const GemCell(colorId: BlockColorId.emerald),
        const GridPosition(6, 1): const GemCell(colorId: BlockColorId.amber),
        const GridPosition(6, 6): const GemCell(colorId: BlockColorId.rose),
        const GridPosition(1, 0): const FilledCell(colorId: BlockColorId.blue),
        const GridPosition(1, 7): const FilledCell(colorId: BlockColorId.blue),
        const GridPosition(6, 0): const FilledCell(colorId: BlockColorId.blue),
        const GridPosition(6, 7): const FilledCell(colorId: BlockColorId.blue),
      },
    ),
    LevelConfig(
      number: 8,
      title: 'Diamond Vault',
      subtitle: 'Slice through the diamond frame to free all 4 gems.',
      chapterName: 'Chapter 2: Gem Hunt',
      difficulty: LevelDifficulty.medium,
      objective: const CollectGemsObjective(4),
      threeStarMaxMoves: 15,
      twoStarMaxMoves: 22,
      allowedPieceIds: PieceCatalog.standardPool,
      initialCells: <GridPosition, BoardCell>{
        const GridPosition(2, 3): const GemCell(colorId: BlockColorId.violet),
        const GridPosition(2, 4): const GemCell(colorId: BlockColorId.violet),
        const GridPosition(5, 3): const GemCell(colorId: BlockColorId.cyan),
        const GridPosition(5, 4): const GemCell(colorId: BlockColorId.cyan),
        const GridPosition(3, 2):
            const FilledCell(colorId: BlockColorId.emerald),
        const GridPosition(4, 2):
            const FilledCell(colorId: BlockColorId.emerald),
        const GridPosition(3, 5):
            const FilledCell(colorId: BlockColorId.emerald),
        const GridPosition(4, 5):
            const FilledCell(colorId: BlockColorId.emerald),
      },
    ),
    LevelConfig(
      number: 9,
      title: 'Line Rush',
      subtitle: 'Clear 8 rows or columns without jamming the grid.',
      chapterName: 'Chapter 2: Gem Hunt',
      difficulty: LevelDifficulty.hard,
      objective: const ClearLinesObjective(8),
      threeStarMaxMoves: 16,
      twoStarMaxMoves: 24,
      allowedPieceIds: PieceCatalog.standardPool,
      initialCells: <GridPosition, BoardCell>{
        const GridPosition(1, 2): const FilledCell(colorId: BlockColorId.amber),
        const GridPosition(1, 5): const FilledCell(colorId: BlockColorId.amber),
        const GridPosition(3, 1): const FilledCell(colorId: BlockColorId.cyan),
        const GridPosition(3, 6): const FilledCell(colorId: BlockColorId.cyan),
        const GridPosition(5, 2): const FilledCell(colorId: BlockColorId.rose),
        const GridPosition(5, 5): const FilledCell(colorId: BlockColorId.rose),
      },
    ),
    LevelConfig(
      number: 10,
      title: 'Gem Cascade',
      subtitle: 'Six rare crystals await—align cross-clears for huge speed!',
      chapterName: 'Chapter 2: Gem Hunt',
      difficulty: LevelDifficulty.hard,
      objective: const CollectGemsObjective(6),
      threeStarMaxMoves: 18,
      twoStarMaxMoves: 26,
      allowedPieceIds: PieceCatalog.expertPool,
      initialCells: <GridPosition, BoardCell>{
        const GridPosition(1, 3): const GemCell(colorId: BlockColorId.cyan),
        const GridPosition(1, 4): const GemCell(colorId: BlockColorId.amber),
        const GridPosition(3, 1): const GemCell(colorId: BlockColorId.emerald),
        const GridPosition(4, 6): const GemCell(colorId: BlockColorId.rose),
        const GridPosition(6, 3): const GemCell(colorId: BlockColorId.violet),
        const GridPosition(6, 4): const GemCell(colorId: BlockColorId.blue),
        const GridPosition(0, 0):
            const FilledCell(colorId: BlockColorId.violet),
        const GridPosition(0, 7):
            const FilledCell(colorId: BlockColorId.violet),
        const GridPosition(7, 0):
            const FilledCell(colorId: BlockColorId.violet),
        const GridPosition(7, 7):
            const FilledCell(colorId: BlockColorId.violet),
      },
    ),
    LevelConfig(
      number: 11,
      title: 'Frost Bite',
      subtitle: 'Armored ice tiles take 2 line clears to shatter.',
      chapterName: 'Chapter 3: Crystal Mastery',
      difficulty: LevelDifficulty.medium,
      objective: const ClearLinesObjective(6),
      threeStarMaxMoves: 14,
      twoStarMaxMoves: 21,
      allowedPieceIds: PieceCatalog.standardPool,
      initialCells: <GridPosition, BoardCell>{
        const GridPosition(3, 3): const ArmoredCell(colorId: BlockColorId.cyan),
        const GridPosition(3, 4): const ArmoredCell(colorId: BlockColorId.cyan),
        const GridPosition(4, 3): const ArmoredCell(colorId: BlockColorId.cyan),
        const GridPosition(4, 4): const ArmoredCell(colorId: BlockColorId.cyan),
      },
    ),
    LevelConfig(
      number: 12,
      title: 'Frozen Treasury',
      subtitle: 'Crack the ice shields and gather all 4 trapped gems.',
      chapterName: 'Chapter 3: Crystal Mastery',
      difficulty: LevelDifficulty.hard,
      objective: const CollectGemsObjective(4),
      threeStarMaxMoves: 16,
      twoStarMaxMoves: 24,
      allowedPieceIds: PieceCatalog.expertPool,
      initialCells: <GridPosition, BoardCell>{
        const GridPosition(2, 2): const GemCell(colorId: BlockColorId.amber),
        const GridPosition(2, 5): const GemCell(colorId: BlockColorId.emerald),
        const GridPosition(5, 2): const GemCell(colorId: BlockColorId.rose),
        const GridPosition(5, 5): const GemCell(colorId: BlockColorId.violet),
        const GridPosition(3, 3): const ArmoredCell(colorId: BlockColorId.blue),
        const GridPosition(3, 4): const ArmoredCell(colorId: BlockColorId.blue),
        const GridPosition(4, 3): const ArmoredCell(colorId: BlockColorId.blue),
        const GridPosition(4, 4): const ArmoredCell(colorId: BlockColorId.blue),
      },
    ),
    LevelConfig(
      number: 13,
      title: 'Combo Engine',
      subtitle: 'Chain multi-line clears to reach 1,600 points fast.',
      chapterName: 'Chapter 3: Crystal Mastery',
      difficulty: LevelDifficulty.hard,
      objective: const ScoreObjective(1600),
      threeStarMaxMoves: 18,
      twoStarMaxMoves: 26,
      allowedPieceIds: PieceCatalog.expertPool,
      initialCells: <GridPosition, BoardCell>{
        const GridPosition(1, 1): const ArmoredCell(colorId: BlockColorId.cyan),
        const GridPosition(1, 6): const ArmoredCell(colorId: BlockColorId.cyan),
        const GridPosition(6, 1): const ArmoredCell(colorId: BlockColorId.cyan),
        const GridPosition(6, 6): const ArmoredCell(colorId: BlockColorId.cyan),
        const GridPosition(3, 3): const GemCell(colorId: BlockColorId.amber),
        const GridPosition(4, 4): const GemCell(colorId: BlockColorId.amber),
      },
    ),
    LevelConfig(
      number: 14,
      title: 'Glacier Maze',
      subtitle: 'Navigate armored ridges to rescue all 6 gems.',
      chapterName: 'Chapter 3: Crystal Mastery',
      difficulty: LevelDifficulty.expert,
      objective: const CollectGemsObjective(6),
      threeStarMaxMoves: 20,
      twoStarMaxMoves: 28,
      allowedPieceIds: PieceCatalog.expertPool,
      initialCells: <GridPosition, BoardCell>{
        const GridPosition(0, 3): const GemCell(colorId: BlockColorId.cyan),
        const GridPosition(0, 4): const GemCell(colorId: BlockColorId.amber),
        const GridPosition(3, 0): const GemCell(colorId: BlockColorId.emerald),
        const GridPosition(4, 7): const GemCell(colorId: BlockColorId.rose),
        const GridPosition(7, 3): const GemCell(colorId: BlockColorId.violet),
        const GridPosition(7, 4): const GemCell(colorId: BlockColorId.blue),
        const GridPosition(2, 2):
            const ArmoredCell(colorId: BlockColorId.violet),
        const GridPosition(2, 5):
            const ArmoredCell(colorId: BlockColorId.violet),
        const GridPosition(5, 2):
            const ArmoredCell(colorId: BlockColorId.violet),
        const GridPosition(5, 5):
            const ArmoredCell(colorId: BlockColorId.violet),
      },
    ),
    LevelConfig(
      number: 15,
      title: 'Grand Master',
      subtitle: 'The ultimate test—score 2,400 points in the Crystal Core!',
      chapterName: 'Chapter 3: Crystal Mastery',
      difficulty: LevelDifficulty.expert,
      objective: const ScoreObjective(2400),
      threeStarMaxMoves: 22,
      twoStarMaxMoves: 32,
      allowedPieceIds: PieceCatalog.expertPool,
      initialCells: <GridPosition, BoardCell>{
        const GridPosition(2, 3): const ArmoredCell(colorId: BlockColorId.cyan),
        const GridPosition(2, 4): const ArmoredCell(colorId: BlockColorId.cyan),
        const GridPosition(5, 3): const ArmoredCell(colorId: BlockColorId.cyan),
        const GridPosition(5, 4): const ArmoredCell(colorId: BlockColorId.cyan),
        const GridPosition(3, 2):
            const ArmoredCell(colorId: BlockColorId.amber),
        const GridPosition(4, 2):
            const ArmoredCell(colorId: BlockColorId.amber),
        const GridPosition(3, 5):
            const ArmoredCell(colorId: BlockColorId.amber),
        const GridPosition(4, 5):
            const ArmoredCell(colorId: BlockColorId.amber),
        const GridPosition(3, 3): const GemCell(colorId: BlockColorId.rose),
        const GridPosition(4, 4): const GemCell(colorId: BlockColorId.emerald),
      },
    ),
  ];

  /// Returns all 15 puzzle levels ordered by stage number.
  List<LevelConfig> getAllLevels() => List<LevelConfig>.unmodifiable(_levels);

  /// Total number of available stages.
  int get totalLevels => _levels.length;

  /// Returns the [LevelConfig] for [levelNumber], or `null` if out of range.
  LevelConfig? getLevel(int levelNumber) {
    if (levelNumber < 1 || levelNumber > _levels.length) {
      return null;
    }
    return _levels[levelNumber - 1];
  }
}
