import 'package:skwer/tetris/game_tetramino.dart';

class PuzzleAnalysis {
  final Map<_Move, int> _moves = {};
  final List<int> remaining = [0, 0, 0];

  void onPuzzleSet(TileIndex tileIndex, int skwer) {
    _moves[_Move(tileIndex, skwer)] =
        (_moves[_Move(tileIndex, skwer)] ?? 0) + 1;
    remaining[skwer]++;
  }

  void onUserMove(TileIndex tileIndex, int skwer) {
    _toggleMoveState(tileIndex, skwer);
  }

  void onUndoUserMove(TileIndex tileIndex, int skwer) {
    _toggleMoveState(tileIndex, skwer, true);
  }

  void _toggleMoveState(TileIndex tileIndex, int skwer, [bool isUndo = false]) {
    final move = _moves[_Move(tileIndex, skwer)];
    if (move != null) {
      final next = move + (isUndo ? 1 : -1);
      _moves[_Move(tileIndex, skwer)] = next;
      if (next >= 0 && !isUndo) {
        remaining[skwer]--;
      } else if (next > 0 && isUndo) {
        remaining[skwer]++;
      }
    }
  }

  void reset() {
    _moves.clear();
    remaining.clear();
    remaining.addAll([0, 0, 0]);
  }
}

class _Move {
  final TileIndex tileIndex;
  final int skwer;

  _Move(this.tileIndex, this.skwer);

  @override
  bool operator ==(Object other) {
    return other is _Move &&
        tileIndex == other.tileIndex &&
        other.skwer == skwer;
  }

  @override
  int get hashCode => Object.hash(tileIndex, skwer);
}
