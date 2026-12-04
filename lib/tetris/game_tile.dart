import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:skwer/mosaic/color_wave.dart';
import 'package:skwer/mosaic/mosaic_tile_painter.dart';
import 'package:skwer/platform.dart';
import 'package:skwer/tetris/game_tile_props.dart';

class GameTile extends StatelessWidget {
  final GameTileProps props;

  const GameTile({Key? key, required this.props}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _Painter(this, MediaQuery.of(context).devicePixelRatio),
      ),
    );
  }
}

class _Painter extends CustomPainter {
  final Paint dropHintPaint = Paint();
  final MosaicTilePainter? tilePainter = Platform.isMobile
      ? MosaicTilePainter(3)
      : null;
  final double density;

  final GameTile widget;

  _Painter(this.widget, this.density)
    : super(
        repaint: Listenable.merge([
          widget.props.dropHintColor,
          if (Platform.isMobile) widget.props.color,
        ]),
      );

  @override
  void paint(Canvas canvas, Size size) {
    const x = 0.88;
    canvas.translate(size.width * (1 - x) / 2, size.height * (1 - x) / 2);
    size = Size(size.width * x, size.height * x);

    final dropHintColor = widget.props.dropHintColor.value;
    if (dropHintColor != null) {
      dropHintPaint.color = dropHintColor;
      canvas.drawRect(
        Rect.fromLTRB(
          0,
          (size.height * 0.95).floorToDouble(),
          size.width,
          size.height,
        ),
        dropHintPaint,
      );
    }

    final color = widget.props.color.value;
    if (color != null && (tilePainter?.isLoaded ?? false)) {
      tilePainter!.paint(
        canvas: canvas,
        size: size,
        density: density,
        waves: [
          ColorWave(
            color: color,
            animation: 0.0,
            rotate: false,
            direction: const Point(0.0, 0.0),
          ),
        ],
        seed: (widget.props.index.hashCode + 1) * 0.001,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
