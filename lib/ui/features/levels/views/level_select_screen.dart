import 'package:flutter/material.dart';

import '../../../../data/repositories/level_repository.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/level_config.dart';
import '../../../../domain/models/level_progress.dart';
import '../../../core/block_colors.dart';
import '../../game/view_models/game_view_model.dart';
import '../../game/views/game_screen.dart';
import '../view_models/level_select_view_model.dart';

/// Home screen displaying chapters, level cards, and star progression.
class LevelSelectScreen extends StatelessWidget {
  /// Creates a level selector backed by [viewModel], [levelRepository], and [progressRepository].
  const LevelSelectScreen({
    super.key,
    required this.viewModel,
    required this.levelRepository,
    required this.progressRepository,
  });

  /// ViewModel driving stage unlock and star state.
  final LevelSelectViewModel viewModel;

  /// Repository used to construct [GameViewModel] for launched stages.
  final LevelRepository levelRepository;

  /// Repository used to persist level completions during gameplay.
  final ProgressRepository progressRepository;

  Future<void> _openLevel(BuildContext context, LevelConfig level) async {
    final gameViewModel = GameViewModel(
      initialLevel: level,
      levelRepository: levelRepository,
      progressRepository: progressRepository,
      onHaptic: GameScreen.triggerHaptic,
    );
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => GameScreen(viewModel: gameViewModel),
        ),
      );
    } finally {
      gameViewModel.dispose();
    }
    if (!context.mounted) {
      return;
    }
    await viewModel.loadProgress();
  }

  Future<void> _showHowToPlay(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: BlockColors.surfaceCard,
          title: const Text('How to Play Block Quest'),
          content: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _RuleItem(
                  icon: Icons.touch_app_rounded,
                  color: BlockColors.accentCyan,
                  title: 'Drag or Tap Pieces',
                  description:
                      'Drag any piece from your tray onto the 8x8 board, or tap a piece and tap a board cell to place it.',
                ),
                SizedBox(height: 12),
                _RuleItem(
                  icon: Icons.auto_awesome_rounded,
                  color: BlockColors.accentGold,
                  title: 'Clear Rows & Columns',
                  description:
                      'Complete any full horizontal row or vertical column to clear tiles and build multi-line combo streaks.',
                ),
                SizedBox(height: 12),
                _RuleItem(
                  icon: Icons.diamond_rounded,
                  color: Color(0xFF34D399),
                  title: 'Gems & Armored Ice',
                  description:
                      'Collect Gems by clearing their row or column. Armored Ice blocks take 2 line clears to shatter completely.',
                ),
              ],
            ),
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Got It'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmResetProgress(BuildContext context) async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: BlockColors.surfaceCard,
          title: const Text('Reset Campaign Progress?'),
          content: const Text(
            'This will clear all earned stars and lock stages after Level 1.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
    if (shouldReset ?? false) {
      await viewModel.resetProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: <Widget>[
            Icon(Icons.grid_view_rounded, color: BlockColors.accentCyan),
            SizedBox(width: 10),
            Text(
              'Block Quest',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'How to play',
            onPressed: () => _showHowToPlay(context),
            icon: const Icon(Icons.help_outline_rounded),
          ),
          IconButton(
            tooltip: 'Reset progress',
            onPressed: () => _confirmResetProgress(context),
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final nextLevel = viewModel.nextRecommendedLevel;
          final chapters = viewModel.chapters;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: CustomScrollView(
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: _CampaignHeaderCard(
                        starsEarned: viewModel.totalStarsEarned,
                        maxStars: viewModel.maxPossibleStars,
                        completedLevels: viewModel.completedLevelsCount,
                        totalLevels: viewModel.levels.length,
                        nextLevel: nextLevel,
                        onPlayNext: () => _openLevel(context, nextLevel),
                      ),
                    ),
                  ),
                  for (final chapter in chapters) ...<Widget>[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                        child: Text(
                          chapter.title,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.3,
                                  ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 210,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.92,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final level = chapter.levels[index];
                            final progress = viewModel.progressFor(level.number);
                            return _LevelCard(
                              level: level,
                              progress: progress,
                              onTap: progress.isUnlocked
                                  ? () => _openLevel(context, level)
                                  : null,
                            );
                          },
                          childCount: chapter.levels.length,
                        ),
                      ),
                    ),
                  ],
                  const SliverToBoxAdapter(child: SizedBox(height: 28)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CampaignHeaderCard extends StatelessWidget {
  const _CampaignHeaderCard({
    required this.starsEarned,
    required this.maxStars,
    required this.completedLevels,
    required this.totalLevels,
    required this.nextLevel,
    required this.onPlayNext,
  });

  final int starsEarned;
  final int maxStars;
  final int completedLevels;
  final int totalLevels;
  final LevelConfig nextLevel;
  final VoidCallback onPlayNext;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 540;
        final summarySection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.star_rounded,
                  color: BlockColors.accentGold,
                  size: 24,
                ),
                const SizedBox(width: 6),
                Text(
                  '$starsEarned / $maxStars Stars',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(width: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: BlockColors.emptyCell,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$completedLevels/$totalLevels Cleared',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Up Next: Level ${nextLevel.number} — ${nextLevel.title}',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              nextLevel.objective.shortLabel,
              style: const TextStyle(
                color: BlockColors.accentCyan,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        );

        final playButton = FilledButton.icon(
          key: const Key('continue_campaign_button'),
          onPressed: onPlayNext,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text('Play Level ${nextLevel.number}'),
        );

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color(0xFF1A284B),
                Color(0xFF121A32),
              ],
            ),
            border: Border.all(color: BlockColors.emptyCellBorder),
          ),
          child: isWide
              ? Row(
                  children: <Widget>[
                    Expanded(child: summarySection),
                    const SizedBox(width: 16),
                    playButton,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    summarySection,
                    const SizedBox(height: 14),
                    playButton,
                  ],
                ),
        );
      },
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.progress,
    required this.onTap,
  });

  final LevelConfig level;
  final LevelProgress progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final unlocked = progress.isUnlocked;
    final diffColor = BlockColors.difficultyColor(level.difficulty);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('level_card_${level.number}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Opacity(
            opacity: unlocked ? 1.0 : 0.45,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: unlocked
                            ? BlockColors.accentCyan.withValues(alpha: 0.16)
                            : BlockColors.emptyCell,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'LVL ${level.number}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          color: unlocked
                              ? BlockColors.accentCyan
                              : Colors.white60,
                        ),
                      ),
                    ),
                    if (!unlocked)
                      const Icon(
                        Icons.lock_rounded,
                        size: 18,
                        color: Colors.white60,
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: diffColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          BlockColors.difficultyLabel(level.difficulty),
                          style: TextStyle(
                            color: diffColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  level.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  level.objective.shortLabel,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Row(
                  children: <Widget>[
                    for (var star = 1; star <= 3; star++)
                      Icon(
                        star <= progress.stars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 20,
                        color: star <= progress.stars
                            ? BlockColors.accentGold
                            : Colors.white30,
                      ),
                    const Spacer(),
                    if (progress.bestScore > 0)
                      Text(
                        '${progress.bestScore}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white60,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleItem extends StatelessWidget {
  const _RuleItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
