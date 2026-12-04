import 'package:material_ui/material_ui.dart';
import 'package:skwer/tetris/game_tile_props.dart';

class GameTile extends StatelessWidget {
  final GameTileProps props;

  const GameTile({Key? key, required this.props}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(child: CustomPaint(painter: _Painter(this)));
  }
}

class _Painter extends CustomPainter {
  final Paint dropHintPaint = Paint();

  final GameTile widget;

  _Painter(this.widget)
    : super(repaint: Listenable.merge([widget.props.dropHintColor]));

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
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
