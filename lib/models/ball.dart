import 'package:flutter/material.dart';
import '../constants/colors.dart';

/// Represents a single ball with a color
class Ball {
  final int colorIndex;

  const Ball(this.colorIndex);

  Color get color => BallColors.getColor(colorIndex);

  Ball copyWith({int? colorIndex}) {
    return Ball(colorIndex ?? this.colorIndex);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Ball && other.colorIndex == colorIndex;
  }

  @override
  int get hashCode => colorIndex.hashCode;

  @override
  String toString() => 'Ball($colorIndex)';
}
