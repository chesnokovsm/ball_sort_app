import 'package:flutter/material.dart';
import '../models/models.dart';
import '../constants/colors.dart';
import '../constants/dimensions.dart';
import 'ball_widget.dart';

/// Widget that renders a 3D-style tube with its balls
class TubeWidget extends StatefulWidget {
  final Tube tube;
  final bool isSelected;
  final bool showError;
  final VoidCallback onTap;
  final int tubeIndex;

  /// Global keys for each ball slot position (for animation coordinates)
  final List<GlobalKey> ballSlotKeys;

  /// Called when cork animation completes (tube just became complete)
  final VoidCallback? onCorkAnimationComplete;

  const TubeWidget({
    super.key,
    required this.tube,
    required this.isSelected,
    required this.showError,
    required this.onTap,
    required this.tubeIndex,
    required this.ballSlotKeys,
    this.onCorkAnimationComplete,
  });

  @override
  State<TubeWidget> createState() => _TubeWidgetState();
}

class _TubeWidgetState extends State<TubeWidget>
    with TickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  late AnimationController _corkController;
  late Animation<double> _corkAnimation;

  bool _wasComplete = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: Duration(milliseconds: Dimensions.shakeDurationMs),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    _corkController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _corkAnimation = CurvedAnimation(
      parent: _corkController,
      curve: Curves.bounceOut,
    );

    // Notify when cork animation completes
    _corkController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onCorkAnimationComplete?.call();
      }
    });

    _wasComplete = widget.tube.isComplete;
    if (_wasComplete) {
      _corkController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(TubeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showError && !oldWidget.showError) {
      _shakeController.forward(from: 0);
    }

    // Animate cork when tube becomes complete
    if (widget.tube.isComplete && !_wasComplete) {
      _corkController.forward(from: 0);
    } else if (!widget.tube.isComplete && _wasComplete) {
      _corkController.reverse();
    }
    _wasComplete = widget.tube.isComplete;
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _corkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) {
          final shakeOffset = _shakeController.isAnimating
              ? (4 * (0.5 - (_shakeAnimation.value % 0.5).abs()))
              : 0.0;

          return Transform.translate(
            offset: Offset(shakeOffset, 0),
            child: child,
          );
        },
        child: _buildTubeWithCork(),
      ),
    );
  }

  Widget _buildTubeWithCork() {
    // Cork drops from 60px above
    const double corkDropHeight = 60.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Cork - drops from above
        AnimatedBuilder(
          animation: _corkAnimation,
          builder: (context, child) {
            final progress = _corkAnimation.value;
            // Drop from above with slight bounce at the end
            final dropOffset = corkDropHeight * (1 - progress);
            final opacity = progress.clamp(0.0, 1.0);

            return Transform.translate(
              offset: Offset(0, -dropOffset),
              child: Opacity(
                opacity: opacity,
                child: child,
              ),
            );
          },
          child: _buildCork(),
        ),
        // Tube
        _buildTube(),
      ],
    );
  }

  Widget _buildCork() {
    return Container(
      width: Dimensions.tubeInnerWidth + 8,
      height: 20,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFD4A574), // Light cork
            Color(0xFFB8956E), // Medium cork
            Color(0xFF8B6914), // Dark cork
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Cork texture lines
          Positioned(
            left: 8,
            top: 6,
            right: 8,
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                color: const Color(0xFF6B4E2A).withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          Positioned(
            left: 12,
            top: 12,
            right: 12,
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                color: const Color(0xFF6B4E2A).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTube() {
    final isComplete = widget.tube.isComplete;

    final borderColor = widget.showError
        ? AppColors.tubeError
        : widget.isSelected
            ? AppColors.tubeSelected
            : isComplete
                ? const Color(0xFF4CAF50).withValues(alpha: 0.7)
                : AppColors.tubeBorder;

    final borderWidth = widget.isSelected ? 3.0 : 2.0;

    final tubeWidth = Dimensions.tubeInnerWidth + Dimensions.tubeWallThickness * 2;

    return Container(
      width: tubeWidth,
      height: Dimensions.tubeHeight,
      decoration: BoxDecoration(
        // Glass-like gradient
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            AppColors.tubeBackground.withValues(alpha: 0.3),
            AppColors.tubeBackground.withValues(alpha: 0.5),
            AppColors.tubeBackground.withValues(alpha: 0.7),
            AppColors.tubeBackground.withValues(alpha: 0.5),
            AppColors.tubeBackground.withValues(alpha: 0.3),
          ],
          stops: const [0.0, 0.2, 0.5, 0.8, 1.0],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(Dimensions.tubeCornerRadius),
          bottomRight: Radius.circular(Dimensions.tubeCornerRadius),
        ),
        border: Border.all(
          color: borderColor,
          width: borderWidth,
        ),
        boxShadow: [
          // Outer shadow
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(3, 3),
          ),
          // Selected glow
          if (widget.isSelected)
            BoxShadow(
              color: AppColors.tubeSelected.withValues(alpha: 0.4),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          // Complete glow
          if (isComplete)
            BoxShadow(
              color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
              blurRadius: 10,
              spreadRadius: 1,
            ),
        ],
      ),
      child: Stack(
        children: [
          // Left glass highlight
          Positioned(
            left: 3,
            top: 10,
            bottom: Dimensions.tubeCornerRadius + 5,
            child: Container(
              width: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.3),
                    Colors.white.withValues(alpha: 0.1),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Right subtle highlight
          Positioned(
            right: 6,
            top: 20,
            bottom: Dimensions.tubeCornerRadius + 15,
            child: Container(
              width: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.15),
                    Colors.white.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          // Balls container
          Padding(
            padding: EdgeInsets.all(Dimensions.tubeWallThickness),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: _buildBallSlots(),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBallSlots() {
    final slots = <Widget>[];

    // Build from bottom to top (index 0 is bottom)
    for (int i = 0; i < Dimensions.tubeCapacity; i++) {
      final ball = i < widget.tube.balls.length ? widget.tube.balls[i] : null;

      slots.insert(
        0,
        Container(
          key: widget.ballSlotKeys[i],
          height: Dimensions.ballDiameter + Dimensions.ballSpacing,
          alignment: Alignment.center,
          child: ball != null
              ? BallWidget(ball: ball)
              : const SizedBox(
                  width: Dimensions.ballDiameter,
                  height: Dimensions.ballDiameter,
                ),
        ),
      );
    }

    return slots;
  }
}
