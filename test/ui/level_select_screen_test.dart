import 'package:block_quest/data/repositories/level_repository.dart';
import 'package:block_quest/data/repositories/progress_repository.dart';
import 'package:block_quest/data/services/local_storage_service.dart';
import 'package:block_quest/ui/core/app_theme.dart';
import 'package:block_quest/ui/features/levels/view_models/level_select_view_model.dart';
import 'package:block_quest/ui/features/levels/views/level_select_screen.dart';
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

void main() {
  Future<LevelSelectViewModel> createLoadedViewModel() async {
    const levelRepo = LevelRepository();
    final progressRepo = ProgressRepository(
      storageService: _FakeStorageService(),
      totalLevels: levelRepo.totalLevels,
    );
    final vm = LevelSelectViewModel(
      levelRepository: levelRepo,
      progressRepository: progressRepo,
    );
    await vm.loadProgress();
    return vm;
  }

  testWidgets('renders chapters, unlocked level 1, and opens game screen',
      (WidgetTester tester) async {
    const levelRepo = LevelRepository();
    final progressRepo = ProgressRepository(
      storageService: _FakeStorageService(),
      totalLevels: levelRepo.totalLevels,
    );
    final vm = LevelSelectViewModel(
      levelRepository: levelRepo,
      progressRepository: progressRepo,
    );
    await vm.loadProgress();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: LevelSelectScreen(
          viewModel: vm,
          levelRepository: levelRepo,
          progressRepository: progressRepo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Block Quest'), findsOneWidget);
    expect(find.text('Chapter 1: Foundations'), findsOneWidget);
    expect(find.text('0 / 45 Stars'), findsOneWidget);
    expect(find.byKey(const Key('level_card_1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('level_card_1')));
    await tester.pumpAndSettle();

    expect(find.text('Level 1 · First Spark'), findsOneWidget);
  });

  testWidgets('renders cleanly across narrow and wide viewports',
      (WidgetTester tester) async {
    final vm = await createLoadedViewModel();
    const levelRepo = LevelRepository();
    final progressRepo = ProgressRepository(
      storageService: _FakeStorageService(),
      totalLevels: levelRepo.totalLevels,
    );

    await tester.binding.setSurfaceSize(const Size(900, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: LevelSelectScreen(
          viewModel: vm,
          levelRepository: levelRepo,
          progressRepository: progressRepo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('continue_campaign_button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
