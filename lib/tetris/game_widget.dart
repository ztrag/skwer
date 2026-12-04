import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skwer/colors.dart';
import 'package:skwer/menu/menu_background.dart';
import 'package:skwer/mosaic/mosaic_tile_board.dart';
import 'package:skwer/platform.dart';
import 'package:skwer/tetris/game.dart';
import 'package:skwer/tetris/game_board.dart';
import 'package:skwer/tetris/game_board_size_hint.dart';
import 'package:skwer/tetris/game_bottom_menu.dart';
import 'package:skwer/tetris/game_overlay_widget.dart';
import 'package:skwer/tetris/game_panel.dart';
import 'package:skwer/tetris/game_props.dart';
import 'package:skwer/tetris/game_tile.dart';
import 'package:skwer/tile/tile_index.dart';
import 'package:skwer/util/fast_key_focus.dart';
import 'package:skwer/util/touch_arrows.dart';

class GameWidget extends StatefulWidget {
  final VoidCallback onExit;

  const GameWidget({Key? key, required this.onExit}) : super(key: key);

  @override
  State<GameWidget> createState() => _GameWidgetState();
}

class _GameWidgetState extends State<GameWidget> with TickerProviderStateMixin {
  late final GameProps gameProps = GameProps(
    onStart: () => game.start(),
    onExit: widget.onExit,
    boardSizeHintController: AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    ),
  );
  late final Game game = Game(gameProps);

  late final Animation<double> _boardSizeHintAnimation = CurveTween(
    curve: Curves.ease,
  ).animate(gameProps.boardSizeHintController);

  late FocusScopeNode _node;
  late Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _node = FocusScopeNode();
    _ticker = Ticker(game.update);
    _ticker.start();
  }

  @override
  void reassemble() {
    super.reassemble();
    game.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _node.dispose();
    gameProps.boardSizeHintController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    return Scaffold(
      body: LayoutBuilder(
        builder: (_, constraints) {
          final bottomMenuHeight = Platform.isMobile ? 64.0 : 16.0;
          final size = Size(
            constraints.maxWidth - 16,
            constraints.maxHeight - bottomMenuHeight - kTopPanelHeight,
          );
          gameProps.size.value = size;

          var board = GameBoard.fromProps(gameProps);
          if (board.isTooSmall) {
            game.onBoardSizeToggled();
          }

          return ValueListenableBuilder(
            valueListenable: game.props.prefs.boardSize,
            builder: (_, _, _) {
              final board = GameBoard.fromProps(gameProps);
              final isTooSmall = board.isTooSmall;

              final numTilesX = board.numTilesX;
              final numTilesY = board.numTilesY;
              final tileSize = board.tileSize;

              if (numTilesX != gameProps.numTilesX ||
                  numTilesY != gameProps.numTilesY) {
                game.resize(numTilesX, numTilesY);
              }

              return FastKeyFocusScope(
                autofocus: true,
                node: _node,
                onKeyEvent: game.onKeyEvent,
                controller: gameProps.keyFocusScopeController,
                child: Stack(
                  children: [
                    ValueListenableBuilder(
                      valueListenable: gameProps.level,
                      builder: (_, level, __) => MenuBackground(
                        radius: 0.8,
                        color: level.gradientColor,
                      ),
                    ),
                    if (!isTooSmall)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Expanded(child: SizedBox.shrink()),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 1.0 * tileSize * numTilesX,
                                    height: kTopPanelHeight,
                                    child: GamePanel(gameProps: gameProps),
                                  ),
                                  TouchArrows(
                                    controller: gameProps.touchArrowsController,
                                    size: Size(
                                      1.0 * tileSize * numTilesX,
                                      1.0 * tileSize * numTilesY,
                                    ),
                                    onTouchEvent: game.onTouchArrowEvent,
                                    child: ValueListenableBuilder(
                                      valueListenable: gameProps.numTiles,
                                      builder: (_, numTiles, __) {
                                        return SizedBox(
                                          width: (numTiles.x + 0.5) * tileSize,
                                          height: (numTiles.y + 0.5) * tileSize,
                                          child: ValueListenableBuilder(
                                            valueListenable: gameProps.level,
                                            builder: (_, level, child) => Container(
                                              decoration: BoxDecoration(
                                                color: skBlack,
                                                border: Border.all(
                                                  color: level.borderColor,
                                                  width: 2,
                                                ),
                                              ),
                                              child: Stack(
                                                children: [
                                                  Positioned(
                                                    left: 0.25 * tileSize,
                                                    top: 0.25 * tileSize,
                                                    right: 0.25 * tileSize,
                                                    bottom: 0.25 * tileSize,
                                                    child: GameBoardSizeHint(
                                                      props: gameProps,
                                                      animation:
                                                          _boardSizeHintAnimation,
                                                    ),
                                                  ),
                                                  child!,
                                                ],
                                              ),
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: List.generate(
                                                numTiles.y,
                                                (y) => Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: List.generate(
                                                    numTiles.x,
                                                    (x) => _buildTile(
                                                      x,
                                                      y,
                                                      tileSize,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const Expanded(child: SizedBox.shrink()),
                              if (Platform.isMobile) ...[
                                GameBottomMenu(
                                  game: game,
                                  onHelp: () => setState(() {
                                    game.props.isPaused.value =
                                        !game.props.isPaused.value;
                                  }),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    if (!isTooSmall && !Platform.isMobile)
                      ValueListenableBuilder(
                        valueListenable: game.props.boardPainter,
                        builder: (context, value, child) => Positioned(
                          left:
                              ((constraints.maxWidth -
                                          (numTilesX * tileSize).toDouble()) /
                                      2)
                                  .roundToDouble(),
                          top:
                              ((constraints.maxHeight -
                                          kTopPanelHeight -
                                          (numTilesY * tileSize).toDouble()) /
                                      2)
                                  .roundToDouble(),
                          child: Column(
                            children: [
                              const SizedBox(height: kTopPanelHeight),
                              SizedBox(
                                width: (numTilesX * tileSize).toDouble(),
                                height: (numTilesY * tileSize).toDouble(),
                                child: MosaicTileBoard(
                                  painter: game.props.boardPainter.value,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (!isTooSmall)
                      ListenableBuilder(
                        listenable: Listenable.merge([
                          gameProps.isGameOver,
                          gameProps.isPaused,
                        ]),
                        builder: (_, __) => gameProps.isShowingOverlay
                            ? GameOverlayWidget(gameProps: gameProps)
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTile(int x, int y, int tileSize) {
    return SizedBox(
      width: 1.0 * tileSize,
      height: 1.0 * tileSize,
      child: GameTile(props: gameProps.tiles[TileIndex(x, y)]!),
    );
  }
}
