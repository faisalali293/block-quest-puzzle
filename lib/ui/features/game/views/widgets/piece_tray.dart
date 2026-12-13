import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../domain/models/block_piece.dart';
import '../../../../core/block_colors.dart';
import 'piece_preview.dart';

/// Three-slot piece tray supporting drag-and-drop and tap-to-select placement.
class PieceTray extends StatelessWidget {
  /// Creates a piece tray displaying [pieces].
  const PieceTray({
    super.key,
    required this.pieces,
    required this.selectedIndex,
    required this.draggingIndex,
    required this.onSlotTap,
    required this.onSlotDragStart,
    required this.onSlotDragUpdate,
    required this.onSlotDragEnd,
    required this.onSlotDragCancel,
  });

  /// Current three tray slots (`null` indicates an already-placed piece).
  final List<BlockPiece?> pieces;

  /// Index of the currently tap-selected piece, or `null`.
  final int? selectedIndex;

  /// Index of the piece currently being dragged, or `null`.
  final int? draggingIndex;

  /// Called when the player taps slot `index`.
  final ValueChanged<int> onSlotTap;

  /// Called when dragging begins on slot `index` at `globalPosition`.
  final void Function(int index, Offset globalPosition) onSlotDragStart;

  /// Called as the active drag moves to `globalPosition`.
  final ValueChanged<Offset> onSlotDragUpdate;

  /// Called when the active drag pointer lifts.
  final VoidCallback onSlotDragEnd;

  /// Called when the active drag gesture is cancelled.
  final VoidCallback onSlotDragCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: BlockColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BlockColors.emptyCellBorder),
      ),
      child: SizedBox(
        height: 108,
        child: Row(
          children: <Widget>[
            for (var index = 0; index < pieces.length; index++) ...<Widget>[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: _TraySlot(
                  slotIndex: index,
                  piece: pieces[index],
                  isSelected: selectedIndex == index,
                  isBeingDragged: draggingIndex == index,
                  onTap: () => onSlotTap(index),
                  onDragStart: (pos) => onSlotDragStart(index, pos),
                  onDragUpdate: onSlotDragUpdate,
                  onDragEnd: onSlotDragEnd,
                  onDragCancel: onSlotDragCancel,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TraySlot extends StatelessWidget {
  const _TraySlot({
    required this.slotIndex,
    required this.piece,
    required this.isSelected,
    required this.isBeingDragged,
    required this.onTap,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onDragCancel,
  });

  final int slotIndex;
  final BlockPiece? piece;
  final bool isSelected;
  final bool isBeingDragged;
  final VoidCallback onTap;
  final ValueChanged<Offset> onDragStart;
  final ValueChanged<Offset> onDragUpdate;
  final VoidCallback onDragEnd;
  final VoidCallback onDragCancel;

  @override
  Widget build(BuildContext context) {
    final activePiece = piece;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxSide = math.min(constraints.maxWidth, constraints.maxHeight);
        final previewCellSize = ((maxSide - 18) / 5).clamp(8.0, 18.0);

        return GestureDetector(
          key: Key('tray_slot_$slotIndex'),
          behavior: HitTestBehavior.opaque,
          onTap: activePiece != null ? onTap : null,
          onPanStart: activePiece != null
              ? (details) => onDragStart(details.globalPosition)
              : null,
          onPanUpdate: activePiece != null
              ? (details) => onDragUpdate(details.globalPosition)
              : null,
          onPanEnd: activePiece != null ? (_) => onDragEnd() : null,
          onPanCancel: activePiece != null ? onDragCancel : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              color: isSelected
                  ? BlockColors.accentCyan.withValues(alpha: 0.14)
                  : BlockColors.boardFrame.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? BlockColors.accentCyan
                    : BlockColors.emptyCellBorder.withValues(alpha: 0.55),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Center(
              child: activePiece == null || isBeingDragged
                  ? const SizedBox.shrink()
                  : Semantics(
                      label: activePiece.name,
                      button: true,
                      selected: isSelected,
                      child: BlockPieceWidget(
                        piece: activePiece,
                        cellSize: previewCellSize,
                        cellGap: 1.5,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
