import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:skwer/mosaic/mosaic_board_painter.dart';
import 'package:skwer/mosaic/mosaic_tile_board.dart';
import 'package:skwer/tetris/game_tetramino.dart';
import 'package:skwer/tetris/game_tile_props.dart';

class TetraminoWidget extends StatelessWidget {
  final Tetramino tetramino;
  final double tileSize;

  const TetraminoWidget({
    Key? key,
    required this.tetramino,
    required this.tileSize,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final positions = tetramino.points(0);
    int? minX;
    int? minY;
    int? maxX;
    int? maxY;
    for (final position in positions) {
      if (minX == null || minX > position.x) {
        minX = position.x;
      }
      if (maxX == null || maxX < position.x) {
        maxX = position.x;
      }
      if (minY == null || minY > position.y) {
        minY = position.y;
      }
      if (maxY == null || maxY < position.y) {
        maxY = position.y;
      }
    }
    final indices = positions
        .map((p) => TileIndex(p.x - minX!, p.y - minY!))
        .toSet();
    final painter = MosaicBoardPainter(
      3,
      boardSize: Point(maxX! - minX! + 1, maxY! - minY! + 1),
    );

    final painterNotifier = ValueNotifier(painter);
    for (var y = minY; y <= maxY; y++) {
      for (var x = minX; x <= maxX; x++) {
        final tileIndex = TileIndex(x - minX, y - minY);
        final props = GameTileProps(tileIndex, boardPainter: painterNotifier);
        props.color.value = indices.contains(tileIndex)
            ? tetramino.color
            : null;
      }
    }
    return SizedBox(
      width: tileSize * (maxX - minX + 1),
      height: tileSize * (maxY - minY + 1),
      child: MosaicTileBoard(painter: painter),
    );
  }
}
