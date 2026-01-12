/// Game dimensions constants
class Dimensions {
  /// Maximum balls per tube
  static const int tubeCapacity = 4;

  /// Ball visual size
  static const double ballDiameter = 44.0;

  /// Tube internal width (slightly larger than ball)
  static const double tubeInnerWidth = 52.0;

  /// Tube wall thickness
  static const double tubeWallThickness = 4.0;

  /// Spacing between balls inside tube
  static const double ballSpacing = 4.0;

  /// Tube corner radius
  static const double tubeCornerRadius = 26.0;

  /// Spacing between tubes
  static const double tubeSpacing = 12.0;

  /// Tube total height (for 4 balls + spacing)
  static double get tubeHeight =>
      (ballDiameter * tubeCapacity) +
      (ballSpacing * (tubeCapacity + 1)) +
      tubeCornerRadius;

  /// Animation duration in milliseconds
  static const int animationDurationMs = 300;

  /// Shake animation duration
  static const int shakeDurationMs = 300;
}
