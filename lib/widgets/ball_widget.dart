import 'package:flutter/material.dart';
import '../models/models.dart';
import '../constants/dimensions.dart';

/// Widget that renders a 3D-style ball with gradient and highlights
class BallWidget extends StatelessWidget {
  final Ball ball;
  final double size;

  const BallWidget({
    super.key,
    required this.ball,
    this.size = Dimensions.ballDiameter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.4),
          radius: 0.9,
          colors: [
            _lighten(ball.color, 0.4),
            _lighten(ball.color, 0.15),
            ball.color,
            _darken(ball.color, 0.15),
            _darken(ball.color, 0.3),
          ],
          stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
        boxShadow: [
          // Main shadow
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 4,
            offset: const Offset(2, 3),
          ),
          // Inner glow
          BoxShadow(
            color: ball.color.withValues(alpha: 0.3),
            blurRadius: 2,
            spreadRadius: -1,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Main highlight (top-left)
          Positioned(
            left: size * 0.15,
            top: size * 0.1,
            child: Container(
              width: size * 0.35,
              height: size * 0.25,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(size * 0.3),
                  topRight: Radius.circular(size * 0.15),
                  bottomLeft: Radius.circular(size * 0.1),
                  bottomRight: Radius.circular(size * 0.2),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.7),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          // Small secondary highlight
          Positioned(
            left: size * 0.55,
            top: size * 0.15,
            child: Container(
              width: size * 0.1,
              height: size * 0.08,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.05),
                color: Colors.white.withValues(alpha: 0.4),
              ),
            ),
          ),
          // Bottom reflection
          Positioned(
            left: size * 0.3,
            bottom: size * 0.1,
            child: Container(
              width: size * 0.4,
              height: size * 0.08,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.04),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.0),
                    Colors.white.withValues(alpha: 0.15),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _lighten(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }

  Color _darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }
}
