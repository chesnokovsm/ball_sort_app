import 'tube.dart';
import 'move.dart';
import 'ball.dart';

/// Represents the complete game state
class GameState {
  final List<Tube> tubes;
  final List<Move> moveHistory;
  final int? selectedTubeIndex;

  const GameState({
    required this.tubes,
    this.moveHistory = const [],
    this.selectedTubeIndex,
  });

  /// Check if a move from source to target is valid
  bool canMove(int fromIndex, int toIndex) {
    if (fromIndex == toIndex) return false;
    if (fromIndex < 0 || fromIndex >= tubes.length) return false;
    if (toIndex < 0 || toIndex >= tubes.length) return false;

    final source = tubes[fromIndex];
    final target = tubes[toIndex];

    // Source must not be empty
    if (source.isEmpty) return false;

    // Target must not be full
    if (target.isFull) return false;

    // Target must be empty OR top color must match
    if (!target.isEmpty && target.topColorIndex != source.topColorIndex) {
      return false;
    }

    return true;
  }

  /// Calculate how many balls would be moved
  int calculateMoveCount(int fromIndex, int toIndex) {
    if (!canMove(fromIndex, toIndex)) return 0;

    final source = tubes[fromIndex];
    final target = tubes[toIndex];

    // Get consecutive same-color balls from top of source
    final sameColorCount = source.topSameColorCount;

    // Limit by free slots in target
    final freeSlots = target.freeSlots;

    return sameColorCount < freeSlots ? sameColorCount : freeSlots;
  }

  /// Execute a move and return new game state
  GameState executeMove(int fromIndex, int toIndex) {
    if (!canMove(fromIndex, toIndex)) return this;

    final moveCount = calculateMoveCount(fromIndex, toIndex);
    if (moveCount == 0) return this;

    final source = tubes[fromIndex];
    final target = tubes[toIndex];

    // Get balls to move
    final ballsToMove = source.topSameColorBalls.take(moveCount).toList();

    // Create new tubes
    final newTubes = List<Tube>.from(tubes);
    newTubes[fromIndex] = source.removeBalls(moveCount);
    newTubes[toIndex] = target.addBalls(ballsToMove);

    // Record move
    final move = Move(
      fromTube: fromIndex,
      toTube: toIndex,
      ballCount: moveCount,
    );

    return GameState(
      tubes: newTubes,
      moveHistory: [...moveHistory, move],
      selectedTubeIndex: null,
    );
  }

  /// Undo the last move
  GameState? undo() {
    if (moveHistory.isEmpty) return null;

    final lastMove = moveHistory.last;
    final source = tubes[lastMove.toTube]; // was target, now source
    final target = tubes[lastMove.fromTube]; // was source, now target

    // Get balls to move back
    final ballsToMove = <Ball>[];
    for (int i = 0; i < lastMove.ballCount; i++) {
      ballsToMove.add(source.balls[source.balls.length - lastMove.ballCount + i]);
    }

    // Create new tubes
    final newTubes = List<Tube>.from(tubes);
    newTubes[lastMove.toTube] = source.removeBalls(lastMove.ballCount);
    newTubes[lastMove.fromTube] = target.addBalls(ballsToMove);

    return GameState(
      tubes: newTubes,
      moveHistory: moveHistory.sublist(0, moveHistory.length - 1),
      selectedTubeIndex: null,
    );
  }

  /// Select a tube
  GameState selectTube(int? index) {
    return GameState(
      tubes: tubes,
      moveHistory: moveHistory,
      selectedTubeIndex: index,
    );
  }

  /// Check if the game is won (all tubes are complete or empty)
  bool get isWon {
    for (final tube in tubes) {
      if (!tube.isEmpty && !tube.isComplete) {
        return false;
      }
    }
    return true;
  }

  /// Check if any move is possible
  bool get hasValidMoves {
    for (int i = 0; i < tubes.length; i++) {
      for (int j = 0; j < tubes.length; j++) {
        if (canMove(i, j)) return true;
      }
    }
    return false;
  }

  /// Get all valid moves from current state
  List<Move> get validMoves {
    final moves = <Move>[];
    for (int i = 0; i < tubes.length; i++) {
      for (int j = 0; j < tubes.length; j++) {
        if (canMove(i, j)) {
          moves.add(Move(
            fromTube: i,
            toTube: j,
            ballCount: calculateMoveCount(i, j),
          ));
        }
      }
    }
    return moves;
  }

  /// Create a copy of this state
  GameState copy() {
    return GameState(
      tubes: tubes.map((t) => t.copy()).toList(),
      moveHistory: List.from(moveHistory),
      selectedTubeIndex: selectedTubeIndex,
    );
  }

  @override
  String toString() {
    return 'GameState(tubes: $tubes, selected: $selectedTubeIndex)';
  }
}
