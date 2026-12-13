import 'package:flutter/material.dart';

import 'data/repositories/level_repository.dart';
import 'data/repositories/progress_repository.dart';
import 'data/services/local_storage_service.dart';
import 'ui/core/app_theme.dart';
import 'ui/features/levels/view_models/level_select_view_model.dart';
import 'ui/features/levels/views/level_select_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  const levelRepository = LevelRepository();
  final storageService = SharedPreferencesStorageService();
  final progressRepository = ProgressRepository(
    storageService: storageService,
    totalLevels: levelRepository.totalLevels,
  );
  final levelSelectViewModel = LevelSelectViewModel(
    levelRepository: levelRepository,
    progressRepository: progressRepository,
  )..loadProgress();

  runApp(
    BlockQuestApp(
      levelRepository: levelRepository,
      progressRepository: progressRepository,
      levelSelectViewModel: levelSelectViewModel,
    ),
  );
}

/// Root Material application widget for the Block Quest Android puzzle game.
class BlockQuestApp extends StatelessWidget {
  /// Creates the Block Quest application with injected repositories and ViewModel.
  const BlockQuestApp({
    super.key,
    required this.levelRepository,
    required this.progressRepository,
    required this.levelSelectViewModel,
  });

  /// Repository supplying campaign levels.
  final LevelRepository levelRepository;

  /// Repository persisting player progression.
  final ProgressRepository progressRepository;

  /// ViewModel driving the home level selector.
  final LevelSelectViewModel levelSelectViewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Block Quest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: LevelSelectScreen(
        viewModel: levelSelectViewModel,
        levelRepository: levelRepository,
        progressRepository: progressRepository,
      ),
    );
  }
}
