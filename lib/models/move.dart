/// Represents a move from one tube to another
class Move {
  final int fromTube;
  final int toTube;
  final int ballCount;

  const Move({
    required this.fromTube,
    required this.toTube,
    required this.ballCount,
  });

  /// Get the reverse of this move (for undo)
  Move get reverse => Move(
        fromTube: toTube,
        toTube: fromTube,
        ballCount: ballCount,
      );

  @override
  String toString() => 'Move($fromTube -> $toTube, $ballCount balls)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Move &&
        other.fromTube == fromTube &&
        other.toTube == toTube &&
        other.ballCount == ballCount;
  }

  @override
  int get hashCode => Object.hash(fromTube, toTube, ballCount);
}
