import 'package:block_quest/data/repositories/progress_repository.dart';
import 'package:block_quest/data/services/local_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryStorageService implements LocalStorageService {
  final Map<String, String> _store = <String, String>{};

  @override
  Future<void> clear() async => _store.clear();

  @override
  Future<String?> readString(String key) async => _store[key];

  @override
  Future<void> writeString(String key, String value) async {
    _store[key] = value;
  }
}

void main() {
  group('ProgressRepository', () {
    late _InMemoryStorageService storage;
    late ProgressRepository repository;

    setUp(() {
      storage = _InMemoryStorageService();
      repository = ProgressRepository(
        storageService: storage,
        totalLevels: 5,
      );
    });

    test('unlocks only level 1 by default', () async {
      final map = await repository.loadAllProgress();

      expect(map[1]?.isUnlocked, isTrue);
      expect(map[1]?.stars, equals(0));
      expect(map[2]?.isUnlocked, isFalse);
      expect(map[5]?.isUnlocked, isFalse);
    });

    test('recordLevelWin persists best metrics and unlocks next level', () async {
      await repository.recordLevelWin(
        levelNumber: 1,
        starsEarned: 2,
        score: 400,
        movesUsed: 10,
      );

      // Replay with fewer stars but higher score and fewer moves.
      await repository.recordLevelWin(
        levelNumber: 1,
        starsEarned: 1,
        score: 520,
        movesUsed: 9,
      );

      final reloadedRepo = ProgressRepository(
        storageService: storage,
        totalLevels: 5,
      );
      final map = await reloadedRepo.loadAllProgress();

      expect(map[1]?.stars, equals(2));
      expect(map[1]?.bestScore, equals(520));
      expect(map[1]?.bestMoves, equals(9));
      expect(map[2]?.isUnlocked, isTrue);
      expect(map[3]?.isUnlocked, isFalse);
    });

    test('resetAllProgress restores initial locked state', () async {
      await repository.recordLevelWin(
        levelNumber: 1,
        starsEarned: 3,
        score: 600,
        movesUsed: 5,
      );

      final reset = await repository.resetAllProgress();
      expect(reset[1]?.isUnlocked, isTrue);
      expect(reset[1]?.stars, equals(0));
      expect(reset[2]?.isUnlocked, isFalse);
    });
  });
}
