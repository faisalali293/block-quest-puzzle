import 'package:flutter/material.dart';

import '../../view_models/game_view_model.dart';
import 'piece_preview.dart';

/// Floating piece layer rendered above the game board while dragging.
class DragOverlay extends StatelessWidget {
  /// Creates a drag overlay positioned relative to [stackKey].
  const DragOverlay({
    super.key,
    required this.activeDrag,
    required this.stackKey,
  });

  /// Active drag state snapshot to display, or `null` when idle.
  final ActiveDragState? activeDrag;

  /// Key of the enclosing [Stack] used to convert global coordinates locally.
  final GlobalKey stackKey;

  @override
  Widget build(BuildContext context) {
    final drag = activeDrag;
    if (drag == null) {
      return const SizedBox.shrink();
    }

    final stackObject = stackKey.currentContext?.findRenderObject();
    final stackBox = stackObject is RenderBox ? stackObject : null;
    final localTopLeft = stackBox != null
        ? stackBox.globalToLocal(drag.pieceTopLeftGlobal)
        : drag.pieceTopLeftGlobal;

    return Positioned(
      left: localTopLeft.dx,
      top: localTopLeft.dy,
      child: IgnorePointer(
        child: Transform.scale(
          scale: 1.03,
          child: BlockPieceWidget(
            piece: drag.piece,
            cellSize: drag.cellSize,
            cellGap: 4.0,
          ),
        ),
      ),
    );
  }
}
