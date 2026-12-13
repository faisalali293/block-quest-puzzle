import 'dart:convert';

import '../../domain/models/level_progress.dart';
import '../models/level_progress_dto.dart';
import '../services/local_storage_service.dart';

/// Repository managing saved star ratings, high scores, and level unlocks.
class ProgressRepository {
  /// Creates a progress repository backed by [storageService].
  ProgressRepository({
    required LocalStorageService storageService,
    required int totalLevels,
  })  : _storageService = storageService,
        _totalLevels = totalLevels;

  static const String _storageKey = 'block_quest_level_progress_v1';

  final LocalStorageService _storageService;
  final int _totalLevels;
  Map<int, LevelProgress>? _cache;

  /// Loads progress for every stage from storage, creating defaults on first run.
  Future<Map<int, LevelProgress>> loadAllProgress() async {
    if (_cache != null) {
      return Map<int, LevelProgress>.unmodifiable(_cache!);
    }

    final map = <int, LevelProgress>{
      for (var level = 1; level <= _totalLevels; level++)
        level: LevelProgress(
          levelNumber: level,
          isUnlocked: level == 1,
        ),
    };

    final raw = await _storageService.readString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List<Object?>) {
          for (final item in decoded) {
            final parsed = LevelProgressDto.fromJson(item);
            if (parsed != null &&
                parsed.levelNumber >= 1 &&
                parsed.levelNumber <= _totalLevels) {
              map[parsed.levelNumber] = parsed.levelNumber == 1
                  ? parsed.copyWith(isUnlocked: true)
                  : parsed;
            }
          }
        }
      } on FormatException {
        // Fallback cleanly to default progress if stored payload is corrupt.
      }
    }

    _cache = map;
    return Map<int, LevelProgress>.unmodifiable(map);
  }

  /// Records completion of [levelNumber], updating stars and unlocking the next stage.
  Future<Map<int, LevelProgress>> recordLevelWin({
    required int levelNumber,
    required int starsEarned,
    required int score,
    required int movesUsed,
  }) async {
    final currentMap = Map<int, LevelProgress>.of(await loadAllProgress());
    final existing = currentMap[levelNumber] ??
        LevelProgress(levelNumber: levelNumber, isUnlocked: true);

    final clampedStars = starsEarned.clamp(1, 3);
    final updatedBestMoves = existing.bestMoves == null
        ? movesUsed
        : (movesUsed < existing.bestMoves! ? movesUsed : existing.bestMoves!);

    currentMap[levelNumber] = existing.copyWith(
      isUnlocked: true,
      stars: clampedStars > existing.stars ? clampedStars : existing.stars,
      bestScore: score > existing.bestScore ? score : existing.bestScore,
      bestMoves: updatedBestMoves,
    );

    final nextLevel = levelNumber + 1;
    if (nextLevel <= _totalLevels) {
      final nextProgress = currentMap[nextLevel] ??
          LevelProgress(levelNumber: nextLevel, isUnlocked: true);
      currentMap[nextLevel] = nextProgress.copyWith(isUnlocked: true);
    }

    await _save(currentMap);
    return Map<int, LevelProgress>.unmodifiable(currentMap);
  }

  /// Resets all saved stage progress back to initial defaults.
  Future<Map<int, LevelProgress>> resetAllProgress() async {
    await _storageService.clear();
    _cache = null;
    return loadAllProgress();
  }

  Future<void> _save(Map<int, LevelProgress> map) async {
    _cache = Map<int, LevelProgress>.of(map);
    final encodedList = <Map<String, Object?>>[
      for (var level = 1; level <= _totalLevels; level++)
        if (map[level] != null) LevelProgressDto(map[level]!).toJson(),
    ];
    await _storageService.writeString(_storageKey, jsonEncode(encodedList));
  }
}
