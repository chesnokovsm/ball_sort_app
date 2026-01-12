import 'package:flutter/material.dart';

/// Palette of distinguishable ball colors
class BallColors {
  static const List<Color> palette = [
    Color(0xFFE53935), // Red
    Color(0xFF1E88E5), // Blue
    Color(0xFF43A047), // Green
    Color(0xFFFFB300), // Amber
    Color(0xFF8E24AA), // Purple
    Color(0xFFFF7043), // Deep Orange
    Color(0xFF00ACC1), // Cyan
    Color(0xFFEC407A), // Pink
    Color(0xFF5C6BC0), // Indigo
    Color(0xFF26A69A), // Teal
    Color(0xFF9CCC65), // Light Green
    Color(0xFF78909C), // Blue Grey
  ];

  static Color getColor(int index) {
    return palette[index % palette.length];
  }
}

/// App theme colors
class AppColors {
  static const Color background = Color(0xFF1A1A2E);
  static const Color tubeBackground = Color(0xFF16213E);
  static const Color tubeBorder = Color(0xFF0F3460);
  static const Color tubeSelected = Color(0xFF00D9FF);
  static const Color tubeError = Color(0xFFFF4444);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color buttonPrimary = Color(0xFF4CAF50);
  static const Color buttonSecondary = Color(0xFF2196F3);
}
