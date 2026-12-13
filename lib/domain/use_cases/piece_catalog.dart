import '../models/block_piece.dart';
import '../models/grid_position.dart';

/// Central catalog of polyomino block pieces used across puzzle levels.
class PieceCatalog {
  PieceCatalog._();

  /// Single 1x1 block.
  static const BlockPiece dot = BlockPiece(
    id: 'dot',
    name: 'Single Block',
    colorId: BlockColorId.amber,
    offsets: <GridPosition>[GridPosition(0, 0)],
    width: 1,
    height: 1,
  );

  /// Horizontal 2x1 domino block.
  static const BlockPiece dominoH = BlockPiece(
    id: 'domino_h',
    name: 'Horizontal Pair',
    colorId: BlockColorId.cyan,
    offsets: <GridPosition>[GridPosition(0, 0), GridPosition(0, 1)],
    width: 2,
    height: 1,
  );

  /// Vertical 1x2 domino block.
  static const BlockPiece dominoV = BlockPiece(
    id: 'domino_v',
    name: 'Vertical Pair',
    colorId: BlockColorId.cyan,
    offsets: <GridPosition>[GridPosition(0, 0), GridPosition(1, 0)],
    width: 1,
    height: 2,
  );

  /// Horizontal 3-cell bar.
  static const BlockPiece bar3H = BlockPiece(
    id: 'bar3_h',
    name: 'Triple Horizontal Bar',
    colorId: BlockColorId.emerald,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(0, 1),
      GridPosition(0, 2),
    ],
    width: 3,
    height: 1,
  );

  /// Vertical 3-cell bar.
  static const BlockPiece bar3V = BlockPiece(
    id: 'bar3_v',
    name: 'Triple Vertical Bar',
    colorId: BlockColorId.emerald,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(1, 0),
      GridPosition(2, 0),
    ],
    width: 1,
    height: 3,
  );

  /// Horizontal 4-cell bar.
  static const BlockPiece bar4H = BlockPiece(
    id: 'bar4_h',
    name: 'Quad Horizontal Bar',
    colorId: BlockColorId.blue,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(0, 1),
      GridPosition(0, 2),
      GridPosition(0, 3),
    ],
    width: 4,
    height: 1,
  );

  /// Vertical 4-cell bar.
  static const BlockPiece bar4V = BlockPiece(
    id: 'bar4_v',
    name: 'Quad Vertical Bar',
    colorId: BlockColorId.blue,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(1, 0),
      GridPosition(2, 0),
      GridPosition(3, 0),
    ],
    width: 1,
    height: 4,
  );

  /// Horizontal 5-cell bar.
  static const BlockPiece bar5H = BlockPiece(
    id: 'bar5_h',
    name: 'Five Horizontal Bar',
    colorId: BlockColorId.rose,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(0, 1),
      GridPosition(0, 2),
      GridPosition(0, 3),
      GridPosition(0, 4),
    ],
    width: 5,
    height: 1,
  );

  /// Vertical 5-cell bar.
  static const BlockPiece bar5V = BlockPiece(
    id: 'bar5_v',
    name: 'Five Vertical Bar',
    colorId: BlockColorId.rose,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(1, 0),
      GridPosition(2, 0),
      GridPosition(3, 0),
      GridPosition(4, 0),
    ],
    width: 1,
    height: 5,
  );

  /// Compact 2x2 square block.
  static const BlockPiece square2 = BlockPiece(
    id: 'square2',
    name: '2x2 Square',
    colorId: BlockColorId.violet,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(0, 1),
      GridPosition(1, 0),
      GridPosition(1, 1),
    ],
    width: 2,
    height: 2,
  );

  /// Large 3x3 square block.
  static const BlockPiece square3 = BlockPiece(
    id: 'square3',
    name: '3x3 Mega Square',
    colorId: BlockColorId.amber,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(0, 1),
      GridPosition(0, 2),
      GridPosition(1, 0),
      GridPosition(1, 1),
      GridPosition(1, 2),
      GridPosition(2, 0),
      GridPosition(2, 1),
      GridPosition(2, 2),
    ],
    width: 3,
    height: 3,
  );

  /// Small 3-cell top-left corner piece.
  static const BlockPiece corner2Tl = BlockPiece(
    id: 'corner2_tl',
    name: 'Small Top-Left Corner',
    colorId: BlockColorId.amber,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(0, 1),
      GridPosition(1, 0),
    ],
    width: 2,
    height: 2,
  );

  /// Small 3-cell bottom-right corner piece.
  static const BlockPiece corner2Br = BlockPiece(
    id: 'corner2_br',
    name: 'Small Bottom-Right Corner',
    colorId: BlockColorId.amber,
    offsets: <GridPosition>[
      GridPosition(0, 1),
      GridPosition(1, 0),
      GridPosition(1, 1),
    ],
    width: 2,
    height: 2,
  );

  /// Tall 4-cell L piece.
  static const BlockPiece l3Left = BlockPiece(
    id: 'l3_left',
    name: 'L Block',
    colorId: BlockColorId.blue,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(1, 0),
      GridPosition(2, 0),
      GridPosition(2, 1),
    ],
    width: 2,
    height: 3,
  );

  /// Tall 4-cell mirrored J piece.
  static const BlockPiece l3Right = BlockPiece(
    id: 'l3_right',
    name: 'Mirrored L Block',
    colorId: BlockColorId.blue,
    offsets: <GridPosition>[
      GridPosition(0, 1),
      GridPosition(1, 1),
      GridPosition(2, 0),
      GridPosition(2, 1),
    ],
    width: 2,
    height: 3,
  );

  /// Large 5-cell top-left L corner piece.
  static const BlockPiece bigLTl = BlockPiece(
    id: 'big_l_tl',
    name: 'Large Top-Left Corner',
    colorId: BlockColorId.violet,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(0, 1),
      GridPosition(0, 2),
      GridPosition(1, 0),
      GridPosition(2, 0),
    ],
    width: 3,
    height: 3,
  );

  /// Large 5-cell bottom-right L corner piece.
  static const BlockPiece bigLBr = BlockPiece(
    id: 'big_l_br',
    name: 'Large Bottom-Right Corner',
    colorId: BlockColorId.violet,
    offsets: <GridPosition>[
      GridPosition(0, 2),
      GridPosition(1, 2),
      GridPosition(2, 0),
      GridPosition(2, 1),
      GridPosition(2, 2),
    ],
    width: 3,
    height: 3,
  );

  /// Upward-pointing 4-cell T tetromino.
  static const BlockPiece tUp = BlockPiece(
    id: 't_up',
    name: 'Upward T Block',
    colorId: BlockColorId.emerald,
    offsets: <GridPosition>[
      GridPosition(0, 1),
      GridPosition(1, 0),
      GridPosition(1, 1),
      GridPosition(1, 2),
    ],
    width: 3,
    height: 2,
  );

  /// Downward-pointing 4-cell T tetromino.
  static const BlockPiece tDown = BlockPiece(
    id: 't_down',
    name: 'Downward T Block',
    colorId: BlockColorId.emerald,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(0, 1),
      GridPosition(0, 2),
      GridPosition(1, 1),
    ],
    width: 3,
    height: 2,
  );

  /// Z-shaped 4-cell tetromino.
  static const BlockPiece zShape = BlockPiece(
    id: 'z_shape',
    name: 'Z Block',
    colorId: BlockColorId.rose,
    offsets: <GridPosition>[
      GridPosition(0, 0),
      GridPosition(0, 1),
      GridPosition(1, 1),
      GridPosition(1, 2),
    ],
    width: 3,
    height: 2,
  );

  /// S-shaped 4-cell tetromino.
  static const BlockPiece sShape = BlockPiece(
    id: 's_shape',
    name: 'S Block',
    colorId: BlockColorId.cyan,
    offsets: <GridPosition>[
      GridPosition(0, 1),
      GridPosition(0, 2),
      GridPosition(1, 0),
      GridPosition(1, 1),
    ],
    width: 3,
    height: 2,
  );

  /// Lookup map of all catalog pieces indexed by [BlockPiece.id].
  static final Map<String, BlockPiece> byId = <String, BlockPiece>{
    for (final piece in allPieces) piece.id: piece,
  };

  /// Complete ordered list of available piece shapes.
  static const List<BlockPiece> allPieces = <BlockPiece>[
    dot,
    dominoH,
    dominoV,
    bar3H,
    bar3V,
    bar4H,
    bar4V,
    bar5H,
    bar5V,
    square2,
    square3,
    corner2Tl,
    corner2Br,
    l3Left,
    l3Right,
    bigLTl,
    bigLBr,
    tUp,
    tDown,
    zShape,
    sShape,
  ];

  /// Starter piece pool featuring compact and forgiving shapes.
  static const List<String> starterPool = <String>[
    'dot',
    'domino_h',
    'domino_v',
    'bar3_h',
    'bar3_v',
    'square2',
    'corner2_tl',
    'corner2_br',
  ];

  /// Intermediate piece pool adding 4-cell bars, L shapes, and T shapes.
  static const List<String> standardPool = <String>[
    ...starterPool,
    'bar4_h',
    'bar4_v',
    'l3_left',
    'l3_right',
    't_up',
    't_down',
  ];

  /// Advanced piece pool including 5-cell bars, 3x3 blocks, and S/Z shapes.
  static const List<String> expertPool = <String>[
    ...standardPool,
    'bar5_h',
    'bar5_v',
    'square3',
    'big_l_tl',
    'big_l_br',
    'z_shape',
    's_shape',
  ];

  /// Returns the [BlockPiece] for [id], throwing an [ArgumentError] if missing.
  static BlockPiece requireById(String id) {
    final piece = byId[id];
    if (piece == null) {
      throw ArgumentError.value(id, 'id', 'Unknown piece catalog identifier');
    }
    return piece;
  }
}
