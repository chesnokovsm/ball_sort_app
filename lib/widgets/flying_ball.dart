import 'package:flutter/material.dart';
import '../models/models.dart';
import '../constants/dimensions.dart';
import 'ball_widget.dart';

/// Animated flying ball for move animation
class FlyingBall extends StatelessWidget {
  final Ball ball;
  final Offset position;

  const FlyingBall({
    super.key,
    required this.ball,
    required this.position,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx - Dimensions.ballDiameter / 2,
      top: position.dy - Dimensions.ballDiameter / 2,
      child: BallWidget(ball: ball),
    );
  }
}
