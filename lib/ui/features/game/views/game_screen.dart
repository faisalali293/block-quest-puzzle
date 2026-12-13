import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/block_colors.dart';
import '../view_models/game_view_model.dart';
import 'widgets/board_grid.dart';
import 'widgets/drag_overlay.dart';
import 'widgets/level_hud.dart';
import 'widgets/level_result_dialog.dart';
import 'widgets/piece_tray.dart';

/// Main interactive block puzzle gameplay screen for an active level.
class GameScreen extends StatefulWidget {
  /// Creates a game screen bound to [viewModel].
  const GameScreen({
    super.key,
    required this.viewModel,
  });

  /// ViewModel driving board state, moves, and win/loss status.
  final GameViewModel viewModel;

  /// Maps [GameHapticEvent] to platform haptic feedback on Android devices.
  static void triggerHaptic(GameHapticEvent event) {
    switch (event) {
      case GameHapticEvent.snap:
        HapticFeedback.selectionClick();
      case GameHapticEvent.place:
        HapticFeedback.lightImpact();
      case GameHapticEvent.lineClear:
        HapticFeedback.mediumImpact();
      case GameHapticEvent.win:
        HapticFeedback.heavyImpact();
      case GameHapticEvent.fail:
        HapticFeedback.vibrate();
    }
  }

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _gridKey = GlobalKey();

  Rect? _resolveBoardRect() {
    final renderObject = _gridKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return null;
    }
    final topLeft = renderObject.localToGlobal(Offset.zero);
    return topLeft & renderObject.size;
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final level = vm.currentLevel;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Level ${level.number} · ${level.title}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                Text(
                  level.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              IconButton(
                key: const Key('restart_level_button'),
                tooltip: 'Restart level',
                onPressed: vm.restartLevel,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: SafeArea(
            child: Stack(
              key: _stackKey,
              children: <Widget>[
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWideLayout = constraints.maxWidth > 620;
                    final boardWidget = _BoardSection(
                      vm: vm,
                      gridKey: _gridKey,
                    );
                    final hudWidget = LevelHud(
                      level: level,
                      score: vm.score,
                      movesUsed: vm.movesUsed,
                      streak: vm.streak,
                      objectiveProgressLabel: vm.objectiveProgressLabel,
                      objectiveProgressRatio: vm.objectiveProgressRatio,
                    );
                    final trayWidget = PieceTray(
                      pieces: vm.tray,
                      selectedIndex: vm.selectedTrayIndex,
                      draggingIndex: vm.activeDrag?.trayIndex,
                      onSlotTap: vm.selectTraySlot,
                      onSlotDragStart: (index, pos) => vm.startDrag(
                        trayIndex: index,
                        pointerGlobal: pos,
                        boardGlobalRect: _resolveBoardRect(),
                      ),
                      onSlotDragUpdate: (pos) => vm.updateDrag(
                        pointerGlobal: pos,
                        boardGlobalRect: _resolveBoardRect(),
                      ),
                      onSlotDragEnd: vm.endDrag,
                      onSlotDragCancel: vm.cancelDrag,
                    );
                    final hintBar = _InteractionHint(
                      hasSelection: vm.selectedPiece != null,
                    );

                    if (isWideLayout) {
                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1020),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                Expanded(
                                  flex: 6,
                                  child: Center(child: boardWidget),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  flex: 5,
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        hudWidget,
                                        const SizedBox(height: 16),
                                        trayWidget,
                                        const SizedBox(height: 10),
                                        hintBar,
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }

                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                          child: Column(
                            children: <Widget>[
                              hudWidget,
                              const SizedBox(height: 10),
                              Expanded(
                                child: Center(child: boardWidget),
                              ),
                              const SizedBox(height: 10),
                              trayWidget,
                              const SizedBox(height: 8),
                              hintBar,
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                DragOverlay(
                  activeDrag: vm.activeDrag,
                  stackKey: _stackKey,
                ),
                if (vm.status is! PlayingStatus)
                  Positioned.fill(
                    child: LevelResultDialog(
                      level: level,
                      status: vm.status,
                      score: vm.score,
                      movesUsed: vm.movesUsed,
                      objectiveProgressLabel: vm.objectiveProgressLabel,
                      hasNextLevel: vm.nextLevel != null,
                      onNextLevel: vm.goToNextLevel,
                      onRetry: vm.restartLevel,
                      onBackToLevels: () => Navigator.of(context).pop(),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BoardSection extends StatelessWidget {
  const _BoardSection({
    required this.vm,
    required this.gridKey,
  });

  final GameViewModel vm;
  final GlobalKey gridKey;

  @override
  Widget build(BuildContext context) {
    final banner = vm.comboBannerText;

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        BoardGrid(
          board: vm.board,
          gridKey: gridKey,
          ghostPiece: vm.activeGhostPiece,
          ghostAnchor: vm.activeGhostAnchor,
          clearPreview: vm.activeClearPreview,
          recentClearedPositions: vm.recentClearedPositions,
          onCellTap: vm.placeSelectedAt,
          onCellHover: vm.updateHoverPreview,
          onBoardExit: () => vm.updateHoverPreview(null),
        ),
        if (banner != null)
          IgnorePointer(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: BlockColors.scaffoldBg.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: BlockColors.accentGold,
                  width: 1.5,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: BlockColors.accentGold.withValues(alpha: 0.35),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: Text(
                banner,
                style: const TextStyle(
                  color: BlockColors.accentGold,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _InteractionHint extends StatelessWidget {
  const _InteractionHint({required this.hasSelection});

  final bool hasSelection;

  @override
  Widget build(BuildContext context) {
    return Text(
      hasSelection
          ? 'Tap any board cell to anchor the selected block here.'
          : 'Drag a piece onto the board, or tap a piece to select & place.',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 12,
        color: hasSelection ? BlockColors.accentCyan : Colors.white54,
        fontWeight: hasSelection ? FontWeight.w600 : FontWeight.w400,
      ),
    );
  }
}
