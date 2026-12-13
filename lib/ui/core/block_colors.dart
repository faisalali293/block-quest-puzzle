import 'package:flutter/material.dart';

import '../../domain/models/block_piece.dart';
import '../../domain/models/level_config.dart';

/// Color pair and border styling for rendering a single block tile.
@immutable
class BlockTileStyle {
  /// Creates a visual style with [light], [dark], and [highlight] colors.
  const BlockTileStyle({
    required this.light,
    required this.dark,
    required this.highlight,
  });

  /// Bright top-left gradient color.
  final Color light;

  /// Deeper bottom-right gradient color.
  final Color dark;

  /// Crisp bevel highlight border color.
  final Color highlight;
}

/// Visual palette helpers mapping domain color and difficulty enums to UI colors.
class BlockColors {
  BlockColors._();

  /// Deep space background behind the puzzle board.
  static const Color scaffoldBg = Color(0xFF0B1020);

  /// Surface color for cards and HUD containers.
  static const Color surfaceCard = Color(0xFF141D36);

  /// Board grid frame color.
  static const Color boardFrame = Color(0xFF10182E);

  /// Default empty grid cell fill color.
  static const Color emptyCell = Color(0xFF1B2747);

  /// Subtle grid border color around empty cells.
  static const Color emptyCellBorder = Color(0xFF283862);

  /// Accent color for line-clear previews and level highlights.
  static const Color accentGold = Color(0xFFFBBF24);

  /// Accent color for primary actions.
  static const Color accentCyan = Color(0xFF22D3EE);

  /// Returns the beveled gradient style for [colorId].
  static BlockTileStyle styleFor(BlockColorId colorId) => switch (colorId) {
        BlockColorId.cyan => const BlockTileStyle(
            light: Color(0xFF22D3EE),
            dark: Color(0xFF0891B2),
            highlight: Color(0xFFA5F3FC),
          ),
        BlockColorId.amber => const BlockTileStyle(
            light: Color(0xFFFBBF24),
            dark: Color(0xFFD97706),
            highlight: Color(0xFFFDE68A),
          ),
        BlockColorId.emerald => const BlockTileStyle(
            light: Color(0xFF34D399),
            dark: Color(0xFF059669),
            highlight: Color(0xFFA7F3D0),
          ),
        BlockColorId.violet => const BlockTileStyle(
            light: Color(0xFFA78BFA),
            dark: Color(0xFF7C3AED),
            highlight: Color(0xFFDDD6FE),
          ),
        BlockColorId.rose => const BlockTileStyle(
            light: Color(0xFFFB7185),
            dark: Color(0xFFE11D48),
            highlight: Color(0xFFFECDD3),
          ),
        BlockColorId.blue => const BlockTileStyle(
            light: Color(0xFF60A5FA),
            dark: Color(0xFF2563EB),
            highlight: Color(0xFFBFDBFE),
          ),
      };

  /// Returns a readable label for [difficulty].
  static String difficultyLabel(LevelDifficulty difficulty) =>
      switch (difficulty) {
        LevelDifficulty.easy => 'Easy',
        LevelDifficulty.medium => 'Medium',
        LevelDifficulty.hard => 'Hard',
        LevelDifficulty.expert => 'Expert',
      };

  /// Returns an accent badge color for [difficulty].
  static Color difficultyColor(LevelDifficulty difficulty) =>
      switch (difficulty) {
        LevelDifficulty.easy => const Color(0xFF34D399),
        LevelDifficulty.medium => const Color(0xFF38BDF8),
        LevelDifficulty.hard => const Color(0xFFF59E0B),
        LevelDifficulty.expert => const Color(0xFFF43F5E),
      };
}
