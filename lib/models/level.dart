/// Level configuration
class LevelConfig {
  final int levelNumber;
  final int colorCount;
  final int emptyTubes;
  final int shuffleMoves;

  const LevelConfig({
    required this.levelNumber,
    required this.colorCount,
    required this.emptyTubes,
    required this.shuffleMoves,
  });

  int get totalTubes => colorCount + emptyTubes;
  int get totalBalls => colorCount * 4;

  @override
  String toString() =>
      'LevelConfig(level: $levelNumber, colors: $colorCount, empty: $emptyTubes, shuffle: $shuffleMoves)';
}

/// Predefined level configurations for 10 levels
class LevelConfigs {
  static const List<LevelConfig> levels = [
    // Level 1-2: 2 colors + 1 empty = 3 tubes
    LevelConfig(levelNumber: 1, colorCount: 2, emptyTubes: 1, shuffleMoves: 15),
    LevelConfig(levelNumber: 2, colorCount: 2, emptyTubes: 1, shuffleMoves: 20),

    // Level 3-4: 3 colors + 1 empty = 4 tubes
    LevelConfig(levelNumber: 3, colorCount: 3, emptyTubes: 1, shuffleMoves: 25),
    LevelConfig(levelNumber: 4, colorCount: 3, emptyTubes: 1, shuffleMoves: 30),

    // Level 5-6: 4 colors + 2 empty = 6 tubes
    LevelConfig(levelNumber: 5, colorCount: 4, emptyTubes: 2, shuffleMoves: 35),
    LevelConfig(levelNumber: 6, colorCount: 4, emptyTubes: 2, shuffleMoves: 40),

    // Level 7-8: 5 colors + 2 empty = 7 tubes
    LevelConfig(levelNumber: 7, colorCount: 5, emptyTubes: 2, shuffleMoves: 45),
    LevelConfig(levelNumber: 8, colorCount: 5, emptyTubes: 2, shuffleMoves: 50),

    // Level 9-10: 6 colors + 2 empty = 8 tubes
    LevelConfig(levelNumber: 9, colorCount: 6, emptyTubes: 2, shuffleMoves: 55),
    LevelConfig(levelNumber: 10, colorCount: 6, emptyTubes: 2, shuffleMoves: 60),
  ];

  static LevelConfig getLevel(int levelNumber) {
    final index = levelNumber - 1;
    if (index < 0 || index >= levels.length) {
      // Return last level config for any level beyond 10
      return levels.last;
    }
    return levels[index];
  }

  static int get totalLevels => levels.length;
}
