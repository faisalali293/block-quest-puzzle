import 'package:flutter/foundation.dart';

/// Saved progression summary for a single puzzle level.
@immutable
class LevelProgress {
  /// Creates a level progression record.
  const LevelProgress({
    required this.levelNumber,
    required this.isUnlocked,
    this.stars = 0,
    this.bestScore = 0,
    this.bestMoves,
  });

  /// One-based stage number this progress belongs to.
  final int levelNumber;

  /// Whether the player has unlocked this level.
  final bool isUnlocked;

  /// Highest star count earned (`0` to `3`).
  final int stars;

  /// Highest score achieved on this level.
  final int bestScore;

  /// Fewest moves used to complete this level, or `null` if never beaten.
  final int? bestMoves;

  /// Whether the player has completed this level at least once.
  bool get isCompleted => stars > 0;

  /// Returns an updated copy of this record with modified fields.
  LevelProgress copyWith({
    bool? isUnlocked,
    int? stars,
    int? bestScore,
    int? bestMoves,
  }) {
    return LevelProgress(
      levelNumber: levelNumber,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      stars: stars ?? this.stars,
      bestScore: bestScore ?? this.bestScore,
      bestMoves: bestMoves ?? this.bestMoves,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LevelProgress &&
          runtimeType == other.runtimeType &&
          levelNumber == other.levelNumber &&
          isUnlocked == other.isUnlocked &&
          stars == other.stars &&
          bestScore == other.bestScore &&
          bestMoves == other.bestMoves;

  @override
  int get hashCode =>
      Object.hash(levelNumber, isUnlocked, stars, bestScore, bestMoves);
}
