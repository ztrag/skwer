import 'package:material_ui/material_ui.dart';
import 'package:skwer/mosaic/mosaic_board_painter.dart';

class MosaicTileBoard extends StatelessWidget {
  final MosaicBoardPainter painter;

  const MosaicTileBoard({super.key, required this.painter});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _MosaicTileBoardPaint(
          this,
          MediaQuery.of(context).devicePixelRatio,
        ),
      ),
    );
  }
}

class _MosaicTileBoardPaint extends CustomPainter {
  final MosaicTileBoard widget;
  final double density;

  _MosaicTileBoardPaint(this.widget, this.density)
    : super(repaint: widget.painter.notifier);

  @override
  void paint(Canvas canvas, Size size) {
    widget.painter.paint(canvas: canvas, size: size, density: density);
  }

  @override
  bool shouldRepaint(covariant _MosaicTileBoardPaint oldDelegate) {
    return oldDelegate.widget.painter != widget.painter;
  }
}
