import 'package:flutter/foundation.dart';

import '../../../../data/repositories/level_repository.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/level_config.dart';
import '../../../../domain/models/level_progress.dart';

/// Immutable chapter grouping of levels for display in the stage map.
@immutable
class ChapterGroup {
  /// Creates a chapter group with [title] and [levels].
  const ChapterGroup({
    required this.title,
    required this.levels,
  });

  /// Display heading of the chapter.
  final String title;

  /// Ordered stages belonging to this chapter.
  final List<LevelConfig> levels;
}

/// ViewModel managing stage selection, progression summary, and reset actions.
class LevelSelectViewModel extends ChangeNotifier {
  /// Creates a level selection ViewModel backed by [levelRepository] and [progressRepository].
  LevelSelectViewModel({
    required LevelRepository levelRepository,
    required ProgressRepository progressRepository,
  })  : _levelRepository = levelRepository,
        _progressRepository = progressRepository;

  final LevelRepository _levelRepository;
  final ProgressRepository _progressRepository;

  bool _isLoading = true;
  Map<int, LevelProgress> _progressByLevel = const <int, LevelProgress>{};

  /// Whether saved level progression is currently being loaded.
  bool get isLoading => _isLoading;

  /// All available campaign levels in order.
  List<LevelConfig> get levels => _levelRepository.getAllLevels();

  /// Saved progression map keyed by level number.
  Map<int, LevelProgress> get progressByLevel => _progressByLevel;

  /// Stages grouped sequentially by [LevelConfig.chapterName].
  List<ChapterGroup> get chapters {
    final grouped = <String, List<LevelConfig>>{};
    for (final level in levels) {
      grouped
          .putIfAbsent(level.chapterName, () => <LevelConfig>[])
          .add(level);
    }
    return grouped.entries
        .map(
          (entry) => ChapterGroup(
            title: entry.key,
            levels: List<LevelConfig>.unmodifiable(entry.value),
          ),
        )
        .toList(growable: false);
  }

  /// Total stars collected across all stages.
  int get totalStarsEarned => _progressByLevel.values
      .fold<int>(0, (sum, progress) => sum + progress.stars);

  /// Maximum possible stars across the entire campaign.
  int get maxPossibleStars => levels.length * 3;

  /// Number of stages completed with at least one star.
  int get completedLevelsCount =>
      _progressByLevel.values.where((p) => p.isCompleted).length;

  /// Highest unlocked stage that has not yet been completed, or the final stage.
  LevelConfig get nextRecommendedLevel {
    for (final level in levels) {
      final progress = progressFor(level.number);
      if (progress.isUnlocked && !progress.isCompleted) {
        return level;
      }
    }
    for (final level in levels.reversed) {
      if (progressFor(level.number).isUnlocked) {
        return level;
      }
    }
    return levels.first;
  }

  /// Returns saved [LevelProgress] for [levelNumber], defaulting safely.
  LevelProgress progressFor(int levelNumber) {
    return _progressByLevel[levelNumber] ??
        LevelProgress(
          levelNumber: levelNumber,
          isUnlocked: levelNumber == 1,
        );
  }

  /// Loads or refreshes all level progression from [ProgressRepository].
  Future<void> loadProgress() async {
    _isLoading = true;
    notifyListeners();
    try {
      _progressByLevel = await _progressRepository.loadAllProgress();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Resets all saved progress back to Level 1 unlocked only.
  Future<void> resetProgress() async {
    _isLoading = true;
    notifyListeners();
    try {
      _progressByLevel = await _progressRepository.resetAllProgress();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
