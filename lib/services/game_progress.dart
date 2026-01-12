import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Service to track game progress (completed levels)
class GameProgress {
  static const String _keyMaxLevel = 'max_unlocked_level';

  SharedPreferences? _prefs;

  // Keep in memory for instant access
  int _maxUnlockedLevel = 1;

  /// Initialize the service
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _maxUnlockedLevel = _prefs?.getInt(_keyMaxLevel) ?? 1;
  }

  /// Get the maximum unlocked level (1-indexed)
  int get maxUnlockedLevel => _maxUnlockedLevel;

  /// Check if a level is unlocked
  bool isLevelUnlocked(int level) {
    return level <= _maxUnlockedLevel;
  }

  /// Complete a level and unlock the next one
  Future<void> completeLevel(int level) async {
    if (level >= _maxUnlockedLevel && level < LevelConfigs.totalLevels) {
      _maxUnlockedLevel = level + 1;
      await _prefs?.setInt(_keyMaxLevel, _maxUnlockedLevel);
    }
  }

  /// Reset all progress
  Future<void> resetProgress() async {
    _maxUnlockedLevel = 1;
    await _prefs?.setInt(_keyMaxLevel, 1);
  }
}
