import 'dart:math';
import 'dart:collection';
import '../models/models.dart';
import '../constants/dimensions.dart';

/// Generates solvable levels with verification
class LevelGenerator {
  final Random _random;

  LevelGenerator([int? seed]) : _random = Random(seed);

  /// Generate a guaranteed solvable game state for a given level
  GameState generateLevel(int levelNumber) {
    final config = LevelConfigs.getLevel(levelNumber);

    // Try to generate a solvable puzzle
    for (int attempt = 0; attempt < 200; attempt++) {
      final state = _createRandomState(config);

      // Skip if already solved or too easy
      if (state.isWon || _isTooEasy(state)) {
        continue;
      }

      // Verify solvability
      if (_isSolvable(state)) {
        return state;
      }
    }

    // Fallback: generate from solved state (guaranteed solvable but maybe easy)
    return _createFromSolvedState(config);
  }

  /// Create a randomly shuffled state
  GameState _createRandomState(LevelConfig config) {
    // Create pool of all balls (4 of each color)
    final allBalls = <Ball>[];
    for (int color = 0; color < config.colorCount; color++) {
      for (int i = 0; i < Dimensions.tubeCapacity; i++) {
        allBalls.add(Ball(color));
      }
    }

    // Shuffle the balls
    allBalls.shuffle(_random);

    // Distribute balls into tubes
    final tubes = <Tube>[];
    int ballIndex = 0;

    for (int t = 0; t < config.colorCount; t++) {
      final tubeBalls = <Ball>[];
      for (int b = 0; b < Dimensions.tubeCapacity; b++) {
        tubeBalls.add(allBalls[ballIndex++]);
      }
      tubes.add(Tube(tubeBalls));
    }

    // Add empty tubes
    for (int i = 0; i < config.emptyTubes; i++) {
      tubes.add(const Tube());
    }

    return GameState(tubes: tubes);
  }

  /// Create state by shuffling from solved (guaranteed solvable)
  GameState _createFromSolvedState(LevelConfig config) {
    final tubes = <Tube>[];

    // Create solved tubes
    for (int color = 0; color < config.colorCount; color++) {
      tubes.add(Tube.fromColors([color, color, color, color]));
    }

    // Add empty tubes
    for (int i = 0; i < config.emptyTubes; i++) {
      tubes.add(const Tube());
    }

    var state = GameState(tubes: tubes);

    // Do random valid moves to shuffle
    for (int i = 0; i < config.shuffleMoves * 2; i++) {
      final moves = state.validMoves;
      if (moves.isEmpty) break;
      final move = moves[_random.nextInt(moves.length)];
      state = state.executeMove(move.fromTube, move.toTube);
    }

    return GameState(
      tubes: state.tubes,
      moveHistory: const [],
    );
  }

  /// Check if puzzle is solvable using BFS
  bool _isSolvable(GameState initialState) {
    final visited = <String>{};
    final queue = Queue<GameState>();

    queue.add(initialState);
    visited.add(_stateToString(initialState));

    int iterations = 0;
    const maxIterations = 50000; // Limit search

    while (queue.isNotEmpty && iterations < maxIterations) {
      iterations++;
      final state = queue.removeFirst();

      if (state.isWon) {
        return true;
      }

      // Try all valid moves
      for (final move in state.validMoves) {
        final newState = state.executeMove(move.fromTube, move.toTube);
        final stateKey = _stateToString(newState);

        if (!visited.contains(stateKey)) {
          visited.add(stateKey);
          queue.add(newState);
        }
      }
    }

    return false;
  }

  /// Convert state to string for hashing
  String _stateToString(GameState state) {
    final buffer = StringBuffer();
    for (final tube in state.tubes) {
      for (final ball in tube.balls) {
        buffer.write(ball.colorIndex);
      }
      buffer.write('|');
    }
    return buffer.toString();
  }

  /// Check if the state is too easy
  bool _isTooEasy(GameState state) {
    int completeTubes = 0;
    int almostCompleteTubes = 0;

    for (final tube in state.tubes) {
      if (tube.isEmpty) continue;

      if (tube.isComplete) {
        completeTubes++;
      } else if (tube.topSameColorCount >= 3) {
        almostCompleteTubes++;
      }
    }

    if (completeTubes > 0) return true;
    if (almostCompleteTubes > 1) return true;

    return false;
  }
}
