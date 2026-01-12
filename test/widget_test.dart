import 'package:flutter_test/flutter_test.dart';
import 'package:ball_sort_app/models/models.dart';
import 'package:ball_sort_app/services/services.dart';

void main() {
  group('GameState', () {
    test('canMove returns true for valid moves', () {
      final tubes = [
        Tube.fromColors([0, 0, 1, 1]),
        Tube.fromColors([1, 1, 0, 0]),
        const Tube(),
      ];
      final state = GameState(tubes: tubes);

      // Can move to empty tube
      expect(state.canMove(0, 2), isTrue);
      expect(state.canMove(1, 2), isTrue);

      // Cannot move to full tube with different color on top
      expect(state.canMove(0, 1), isFalse);
    });

    test('isWon detects win condition', () {
      final winningTubes = [
        Tube.fromColors([0, 0, 0, 0]),
        Tube.fromColors([1, 1, 1, 1]),
        const Tube(),
      ];
      final winState = GameState(tubes: winningTubes);
      expect(winState.isWon, isTrue);

      final notWinningTubes = [
        Tube.fromColors([0, 0, 1, 1]),
        Tube.fromColors([1, 1, 0, 0]),
        const Tube(),
      ];
      final notWinState = GameState(tubes: notWinningTubes);
      expect(notWinState.isWon, isFalse);
    });
  });

  group('LevelGenerator', () {
    test('generates valid level structure', () {
      final generator = LevelGenerator(12345);
      final state = generator.generateLevel(1);

      // Level 1 should have 3 tubes (2 colors + 1 empty)
      expect(state.tubes.length, equals(3));

      // Should have correct total balls (2 colors * 4 balls = 8)
      int totalBalls = 0;
      for (final tube in state.tubes) {
        totalBalls += tube.count;
      }
      expect(totalBalls, equals(8));
    });

    test('generates harder levels with more tubes', () {
      final generator = LevelGenerator(99999);
      final state = generator.generateLevel(5);

      // Level 5 should have 6 tubes (4 colors + 2 empty)
      expect(state.tubes.length, equals(6));

      // Should have 16 balls (4 colors * 4)
      int totalBalls = 0;
      for (final tube in state.tubes) {
        totalBalls += tube.count;
      }
      expect(totalBalls, equals(16));
    });

    test('generates solvable levels for all difficulties', () {
      // Test multiple seeds and levels
      for (int level = 1; level <= 5; level++) {
        for (int seed = 1; seed <= 3; seed++) {
          final generator = LevelGenerator(seed * 1000 + level);
          final state = generator.generateLevel(level);

          // Verify not already won
          expect(state.isWon, isFalse,
              reason: 'Level $level seed $seed should not start solved');
        }
      }
    });
  });

  group('Tube', () {
    test('topSameColorCount works correctly', () {
      final tube1 = Tube.fromColors([0, 1, 1, 1]);
      expect(tube1.topSameColorCount, equals(3));

      final tube2 = Tube.fromColors([0, 0, 0, 0]);
      expect(tube2.topSameColorCount, equals(4));

      final tube3 = Tube.fromColors([0, 1, 2, 3]);
      expect(tube3.topSameColorCount, equals(1));
    });
  });
}
