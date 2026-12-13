import '../../domain/models/level_progress.dart';

/// Data transfer object handling JSON serialization for [LevelProgress].
class LevelProgressDto {
  /// Creates a serialization wrapper around [progress].
  const LevelProgressDto(this.progress);

  /// Domain model represented by this DTO.
  final LevelProgress progress;

  /// Converts a decoded JSON map into a [LevelProgress], or `null` if invalid.
  static LevelProgress? fromJson(Object? json) {
    if (json is Map<String, Object?>) {
      if (json
          case {
            'levelNumber': final int levelNumber,
            'isUnlocked': final bool isUnlocked,
            'stars': final int stars,
            'bestScore': final int bestScore,
          }) {
        final bestMoves = json['bestMoves'];
        return LevelProgress(
          levelNumber: levelNumber,
          isUnlocked: isUnlocked,
          stars: stars.clamp(0, 3),
          bestScore: bestScore,
          bestMoves: bestMoves is int ? bestMoves : null,
        );
      }
    }
    return null;
  }

  /// Serializes [progress] into a JSON-compatible map.
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'levelNumber': progress.levelNumber,
      'isUnlocked': progress.isUnlocked,
      'stars': progress.stars,
      'bestScore': progress.bestScore,
      'bestMoves': progress.bestMoves,
    };
  }
}
