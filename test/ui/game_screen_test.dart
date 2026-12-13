import 'dart:math';

import 'package:block_quest/data/repositories/level_repository.dart';
import 'package:block_quest/data/repositories/progress_repository.dart';
import 'package:block_quest/data/services/local_storage_service.dart';
import 'package:block_quest/domain/models/block_piece.dart';
import 'package:block_quest/domain/models/board_state.dart';
import 'package:block_quest/domain/models/grid_position.dart';
import 'package:block_quest/domain/models/level_config.dart';
import 'package:block_quest/domain/models/level_objective.dart';
import 'package:block_quest/domain/use_cases/piece_catalog.dart';
import 'package:block_quest/domain/use_cases/puzzle_engine.dart';
import 'package:block_quest/ui/core/app_theme.dart';
import 'package:block_quest/ui/features/game/view_models/game_view_model.dart';
import 'package:block_quest/ui/features/game/views/game_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeStorageService implements LocalStorageService {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<void> clear() async => _values.clear();

  @override
  Future<String?> readString(String key) async => _values[key];

  @override
  Future<void> writeString(String key, String value) async {
    _values[key] = value;
  }
}

class _FixedTrayEngine extends PuzzleEngine {
  _FixedTrayEngine() : super(random: Random(1));

  @override
  List<BlockPiece?> dealTray({
    required BoardState board,
    required List<String> allowedPieceIds,
  }) {
    return <BlockPiece?>[
      PieceCatalog.dot,
      PieceCatalog.square2,
      PieceCatalog.square2,
    ];
  }
}

void main() {
  testWidgets('tap-to-select places block, clears line, and shows win dialog',
      (WidgetTester tester) async {
    const levelRepo = LevelRepository();
    final progressRepo = ProgressRepository(
      storageService: _FakeStorageService(),
      totalLevels: levelRepo.totalLevels,
    );

    final quickWinLevel = LevelConfig(
      number: 1,
      title: 'Quick Clear',
      subtitle: 'Finish row 0 to win.',
      chapterName: 'Test Chapter',
      difficulty: LevelDifficulty.easy,
      objective: const ClearLinesObjective(1),
      threeStarMaxMoves: 2,
      twoStarMaxMoves: 4,
      allowedPieceIds: const <String>['dot'],
      initialCells: <GridPosition, BoardCell>{
        for (var col = 1; col < 8; col++)
          GridPosition(0, col): const FilledCell(colorId: BlockColorId.cyan),
      },
    );

    final viewModel = GameViewModel(
      initialLevel: quickWinLevel,
      levelRepository: levelRepo,
      progressRepository: progressRepo,
      engine: PuzzleEngine(random: Random(1)),
    );
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: GameScreen(viewModel: viewModel),
      ),
    );
    await tester.pump();

    expect(find.text('0 / 1 lines'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tray_slot_0')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('board_cell_0_0')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('level_win_dialog')), findsOneWidget);
    expect(find.text('Level 1 Cleared!'), findsOneWidget);
    expect(find.byKey(const Key('next_level_button')), findsOneWidget);
  });

  testWidgets('out-of-moves state shows failure dialog and retry resets board',
      (WidgetTester tester) async {
    const levelRepo = LevelRepository();
    final progressRepo = ProgressRepository(
      storageService: _FakeStorageService(),
      totalLevels: levelRepo.totalLevels,
    );

    // Leave isolated corner 1x1 holes at (0,0), (0,7), (7,0), and (7,7) so
    // placing the dot at (7,7) neither completes row 7 nor col 7, and leaves
    // only single-cell holes where neither 2x2 square can fit.
    final deadEndAfterOneMove = LevelConfig(
      number: 1,
      title: 'Tight Squeeze',
      subtitle: 'Needs 5 lines.',
      chapterName: 'Test Chapter',
      difficulty: LevelDifficulty.hard,
      objective: const ClearLinesObjective(5),
      threeStarMaxMoves: 3,
      twoStarMaxMoves: 5,
      allowedPieceIds: const <String>['dot', 'square2'],
      initialCells: <GridPosition, BoardCell>{
        for (var r = 0; r < 8; r++)
          for (var c = 0; c < 8; c++)
            if (!((r == 0 || r == 7) && (c == 0 || c == 7)))
              GridPosition(r, c): const FilledCell(colorId: BlockColorId.blue),
      },
    );

    final viewModel = GameViewModel(
      initialLevel: deadEndAfterOneMove,
      levelRepository: levelRepo,
      progressRepository: progressRepo,
      engine: _FixedTrayEngine(),
    );
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: GameScreen(viewModel: viewModel),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('tray_slot_0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('board_cell_7_7')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('level_fail_dialog')), findsOneWidget);
    expect(find.text('Out of Moves'), findsOneWidget);

    await tester.tap(find.byKey(const Key('retry_level_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('level_fail_dialog')), findsNothing);
    expect(viewModel.movesUsed, equals(0));
  });

  testWidgets('wide landscape layout places board and restarts cleanly',
      (WidgetTester tester) async {
    const levelRepo = LevelRepository();
    final progressRepo = ProgressRepository(
      storageService: _FakeStorageService(),
      totalLevels: levelRepo.totalLevels,
    );

    final viewModel = GameViewModel(
      initialLevel: levelRepo.getLevel(1)!,
      levelRepository: levelRepo,
      progressRepository: progressRepo,
      engine: PuzzleEngine(random: Random(3)),
    );
    addTearDown(viewModel.dispose);

    await tester.binding.setSurfaceSize(const Size(960, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: GameScreen(viewModel: viewModel),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('tray_slot_0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('board_cell_0_0')));
    await tester.pump();

    final movesWidget =
        tester.widget<Text>(find.byKey(const Key('hud_moves_value')));
    expect(movesWidget.data, equals('1'));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('restart_level_button')));
    await tester.pump();
    expect(viewModel.movesUsed, equals(0));
  });
}
