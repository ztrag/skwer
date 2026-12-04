import 'dart:math';

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:skwer/mosaic/mosaic_board_painter.dart';
import 'package:skwer/platform.dart';
import 'package:skwer/tetris/game_prefs.dart';
import 'package:skwer/tetris/game_tetramino.dart';
import 'package:skwer/tetris/game_tile_props.dart';
import 'package:skwer/tetris/level.dart';
import 'package:skwer/util/fast_key_focus.dart';
import 'package:skwer/util/touch_arrows.dart';
import 'package:skwer/util/value_change.dart';

const kTopPanelHeight = 100.0;

class GameProps {
  final ValueNotifier<Size> size = ValueNotifier(Size.zero);
  final ValueNotifier<Point<int>> numTiles = ValueNotifier(
    const Point<int>(0, 0),
  );
  final Map<TileIndex, GameTileProps> tiles = <TileIndex, GameTileProps>{};

  final ValueNotifier<int> score = ValueNotifier(0);
  final ValueNotifier<Level> level = ValueNotifier(kLevels.first);
  final ValueNotifier<bool> isGameOver = ValueNotifier(false);
  final ValueNotifier<bool> isPaused = ValueNotifier(false);

  final ValueNotifier<ValueChange<GameTetramino?>> tetramino = ValueNotifier(
    ValueChange<GameTetramino?>(null, null),
  );
  final ValueNotifier<Tetramino> nextTetramino = ValueNotifier(Tetramino.t);
  late final ValueNotifier<MosaicBoardPainter> boardPainter = ValueNotifier(
    MosaicBoardPainter(3, boardSize: numTiles.value),
  );

  final AnimationController boardSizeHintController;
  final FastKeyFocusController keyFocusScopeController =
      FastKeyFocusController();
  final TouchArrowsController touchArrowsController = TouchArrowsController();

  final GamePrefs prefs = GamePrefs();

  final VoidCallback onExit;
  final VoidCallback onStart;

  FastKeyEventCallback? onOverlayKeyEvent;

  GameProps({
    required this.onStart,
    required this.onExit,
    required this.boardSizeHintController,
  }) {
    numTiles.addListener(() {
      tiles.removeWhere((key, _) => key.x >= numTilesX || key.y >= numTilesY);
      for (var x = 0; x < numTilesX; x++) {
        for (var y = 0; y < numTilesY; y++) {
          final tileIndex = TileIndex(x, y);
          tiles[tileIndex] =
              tiles[tileIndex] ??
              GameTileProps(
                tileIndex,
                boardPainter: !Platform.isMobile ? boardPainter : null,
              );
        }
      }
      boardPainter.value = MosaicBoardPainter(3, boardSize: numTiles.value);
    });
  }

  int get numTilesX => numTiles.value.x;

  int get numTilesY => numTiles.value.y;

  bool get isShowingOverlay => isPaused.value || isGameOver.value;
}
