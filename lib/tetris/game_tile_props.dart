import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skwer/mosaic/color_wave.dart';
import 'package:skwer/mosaic/mosaic_board_painter.dart';
import 'package:skwer/tile/tile_index.dart';

class GameTileProps {
  final TileIndex index;
  final ValueListenable<MosaicBoardPainter>? boardPainter;

  final ValueNotifier<Color?> color = ValueNotifier(null);
  final ValueNotifier<Color?> dropHintColor = ValueNotifier(null);

  GameTileProps(this.index, {this.boardPainter}) {
    if (boardPainter == null) {
      return;
    }

    color.addListener(() {
      boardPainter!.value.prepare(
        index: index,
        scale: color.value == null ? 0.0 : 0.9,
        waves: [
          ColorWave(
            color: color.value ?? Colors.transparent,
            animation: 0.0,
            rotate: false,
            direction: const Point(0.0, 0.0),
          ),
        ],
      );
    });
  }

  bool get isOccupied => color.value != null;
}
