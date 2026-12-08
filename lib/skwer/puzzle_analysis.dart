import 'package:skwer/tetris/game_tetramino.dart';

class PuzzleAnalysis {
  final Map<Move, int> moves = {};
  final List<int> remaining = [0, 0, 0];

  void onPuzzleSet(TileIndex tileIndex, int skwer) {
    moves[Move(tileIndex, skwer)] =
        (moves[Move(tileIndex, skwer)] ?? 0) + 1;
    remaining[skwer]++;
  }

  void onUserMove(TileIndex tileIndex, int skwer) {
    _toggleMoveState(tileIndex, skwer);
  }

  void onUndoUserMove(TileIndex tileIndex, int skwer) {
    _toggleMoveState(tileIndex, skwer, true);
  }

  void _toggleMoveState(TileIndex tileIndex, int skwer, [bool isUndo = false]) {
    final move = moves[Move(tileIndex, skwer)];
    if (move != null) {
      final next = move + (isUndo ? 1 : -1);
      moves[Move(tileIndex, skwer)] = next;
      if (next >= 0 && !isUndo) {
        remaining[skwer]--;
      } else if (next > 0 && isUndo) {
        remaining[skwer]++;
      }
    }
  }

  void reset() {
    moves.clear();
    remaining.clear();
    remaining.addAll([0, 0, 0]);
  }
}

class Move {
  final TileIndex tileIndex;
  final int skwer;

  Move(this.tileIndex, this.skwer);

  @override
  bool operator ==(Object other) {
    return other is Move &&
        tileIndex == other.tileIndex &&
        other.skwer == skwer;
  }

  @override
  int get hashCode => Object.hash(tileIndex, skwer);
}
