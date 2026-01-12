import '../constants/dimensions.dart';
import 'ball.dart';

/// Represents a tube that can hold up to 4 balls
class Tube {
  /// Balls in the tube (index 0 is bottom, last index is top)
  final List<Ball> balls;

  const Tube([this.balls = const []]);

  /// Create tube with list of color indices
  factory Tube.fromColors(List<int> colorIndices) {
    return Tube(colorIndices.map((i) => Ball(i)).toList());
  }

  /// Whether the tube is empty
  bool get isEmpty => balls.isEmpty;

  /// Whether the tube is full (4 balls)
  bool get isFull => balls.length >= Dimensions.tubeCapacity;

  /// Number of balls in the tube
  int get count => balls.length;

  /// Number of free slots
  int get freeSlots => Dimensions.tubeCapacity - balls.length;

  /// Get top ball (or null if empty)
  Ball? get topBall => balls.isEmpty ? null : balls.last;

  /// Get the color index of the top ball (or -1 if empty)
  int get topColorIndex => topBall?.colorIndex ?? -1;

  /// Check if tube is complete (full and all same color)
  bool get isComplete {
    if (!isFull) return false;
    final firstColor = balls.first.colorIndex;
    return balls.every((b) => b.colorIndex == firstColor);
  }

  /// Check if tube is sorted (all balls same color, not necessarily full)
  bool get isSorted {
    if (isEmpty) return true;
    final firstColor = balls.first.colorIndex;
    return balls.every((b) => b.colorIndex == firstColor);
  }

  /// Count consecutive same-color balls from top
  int get topSameColorCount {
    if (isEmpty) return 0;
    int count = 1;
    final topColor = balls.last.colorIndex;
    for (int i = balls.length - 2; i >= 0; i--) {
      if (balls[i].colorIndex == topColor) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  /// Get the top consecutive same-color balls
  List<Ball> get topSameColorBalls {
    if (isEmpty) return [];
    final count = topSameColorCount;
    return balls.sublist(balls.length - count);
  }

  /// Remove N balls from top and return new tube
  Tube removeBalls(int n) {
    if (n <= 0 || n > balls.length) return this;
    return Tube(balls.sublist(0, balls.length - n));
  }

  /// Add balls to top and return new tube
  Tube addBalls(List<Ball> newBalls) {
    if (balls.length + newBalls.length > Dimensions.tubeCapacity) {
      throw StateError('Cannot add balls: tube would overflow');
    }
    return Tube([...balls, ...newBalls]);
  }

  /// Create a copy of this tube
  Tube copy() => Tube(List.from(balls));

  @override
  String toString() {
    final colors = balls.map((b) => b.colorIndex).join(',');
    return 'Tube[$colors]';
  }
}
