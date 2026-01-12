import 'package:flutter/material.dart';
import '../models/models.dart';
import '../constants/colors.dart';
import '../constants/dimensions.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

class GameScreen extends StatefulWidget {
  final int levelNumber;
  final GameProgress gameProgress;

  const GameScreen({
    super.key,
    required this.levelNumber,
    required this.gameProgress,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late GameState _gameState;

  // Animation state
  bool _isAnimating = false;
  AnimationController? _moveAnimationController;
  List<Animation<Offset>>? _ballAnimations;
  List<Ball>? _flyingBalls;

  // Win state - wait for cork animation
  bool _pendingWinDialog = false;

  // Error feedback
  int? _errorTubeIndex;

  // Global keys for ball slot positions (for animation coordinate calculation)
  late List<List<GlobalKey>> _ballSlotKeys;

  // Key for the game area stack (to get global coordinates)
  final GlobalKey _gameAreaKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _initLevel();
  }

  void _initLevel() {
    // Use current time as seed for random puzzles
    final generator = LevelGenerator(DateTime.now().microsecondsSinceEpoch);
    _gameState = generator.generateLevel(widget.levelNumber);
    _initBallSlotKeys();
  }

  void _initBallSlotKeys() {
    _ballSlotKeys = List.generate(
      _gameState.tubes.length,
      (_) => List.generate(
        Dimensions.tubeCapacity,
        (_) => GlobalKey(),
      ),
    );
  }

  @override
  void dispose() {
    _moveAnimationController?.dispose();
    super.dispose();
  }

  void _onTubeTapped(int tubeIndex) {
    if (_isAnimating) return;

    setState(() {
      _errorTubeIndex = null;
    });

    if (_gameState.selectedTubeIndex == null) {
      // No tube selected - select this one if it's not empty
      if (!_gameState.tubes[tubeIndex].isEmpty) {
        setState(() {
          _gameState = _gameState.selectTube(tubeIndex);
        });
      }
    } else if (_gameState.selectedTubeIndex == tubeIndex) {
      // Same tube tapped - deselect
      setState(() {
        _gameState = _gameState.selectTube(null);
      });
    } else {
      // Different tube tapped - try to move
      final sourceIndex = _gameState.selectedTubeIndex!;
      if (_gameState.canMove(sourceIndex, tubeIndex)) {
        _animateMove(sourceIndex, tubeIndex);
      } else {
        // Invalid move - show error feedback
        setState(() {
          _errorTubeIndex = tubeIndex;
          _gameState = _gameState.selectTube(null);
        });
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            setState(() {
              _errorTubeIndex = null;
            });
          }
        });
      }
    }
  }

  void _animateMove(int fromIndex, int toIndex) {
    final moveCount = _gameState.calculateMoveCount(fromIndex, toIndex);
    if (moveCount == 0) return;

    final sourceTube = _gameState.tubes[fromIndex];
    final targetTube = _gameState.tubes[toIndex];

    // Get balls to move
    final ballsToMove = sourceTube.topSameColorBalls.take(moveCount).toList();

    // Calculate positions
    final sourcePositions = <Offset>[];
    final targetPositions = <Offset>[];

    // Get game area render box for coordinate conversion
    final gameAreaBox =
        _gameAreaKey.currentContext?.findRenderObject() as RenderBox?;
    if (gameAreaBox == null) {
      // Fallback: execute move without animation
      _executeMove(fromIndex, toIndex);
      return;
    }

    // Source positions (top balls in source tube)
    for (int i = 0; i < moveCount; i++) {
      final ballIndex = sourceTube.balls.length - 1 - i;
      final key = _ballSlotKeys[fromIndex][ballIndex];
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box != null) {
        final pos = box.localToGlobal(
          Offset(box.size.width / 2, box.size.height / 2),
          ancestor: gameAreaBox,
        );
        sourcePositions.add(pos);
      }
    }

    // Target positions (next empty slots in target tube)
    for (int i = 0; i < moveCount; i++) {
      final targetSlot = targetTube.balls.length + i;
      final key = _ballSlotKeys[toIndex][targetSlot];
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box != null) {
        final pos = box.localToGlobal(
          Offset(box.size.width / 2, box.size.height / 2),
          ancestor: gameAreaBox,
        );
        targetPositions.add(pos);
      }
    }

    if (sourcePositions.length != moveCount ||
        targetPositions.length != moveCount) {
      // Fallback: execute move without animation
      _executeMove(fromIndex, toIndex);
      return;
    }

    // Temporarily remove balls from source (they'll be shown as flying)
    setState(() {
      _isAnimating = true;
      _flyingBalls = ballsToMove.reversed.toList();

      // Update game state to remove balls visually (but not in history yet)
      final newTubes = List<Tube>.from(_gameState.tubes);
      newTubes[fromIndex] = sourceTube.removeBalls(moveCount);
      _gameState = GameState(
        tubes: newTubes,
        moveHistory: _gameState.moveHistory,
        selectedTubeIndex: null,
      );
    });

    // Create animation controller
    _moveAnimationController = AnimationController(
      duration: Duration(milliseconds: Dimensions.animationDurationMs),
      vsync: this,
    );

    // Create ball animations with arc path
    _ballAnimations = [];
    for (int i = 0; i < moveCount; i++) {
      final animation = Tween<Offset>(
        begin: sourcePositions[i],
        end: targetPositions[moveCount - 1 - i],
      ).animate(CurvedAnimation(
        parent: _moveAnimationController!,
        curve: Curves.easeInOutCubic,
      ));
      _ballAnimations!.add(animation);
    }

    _moveAnimationController!.addListener(() {
      setState(() {});
    });

    _moveAnimationController!.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _completeAnimation(fromIndex, toIndex, moveCount);
      }
    });

    _moveAnimationController!.forward();
  }

  void _completeAnimation(int fromIndex, int toIndex, int moveCount) {
    // Get the original state before animation
    final originalTubes = List<Tube>.from(_gameState.tubes);

    // Add balls to target
    final ballsToAdd = _flyingBalls!.reversed.toList();
    originalTubes[toIndex] = originalTubes[toIndex].addBalls(ballsToAdd);

    // Record move in history
    final move = Move(
      fromTube: fromIndex,
      toTube: toIndex,
      ballCount: moveCount,
    );

    setState(() {
      _gameState = GameState(
        tubes: originalTubes,
        moveHistory: [..._gameState.moveHistory, move],
        selectedTubeIndex: null,
      );
      _isAnimating = false;
      _flyingBalls = null;
      _ballAnimations = null;
    });

    _moveAnimationController?.dispose();
    _moveAnimationController = null;

    // Check for win - wait for cork animation
    if (_gameState.isWon) {
      _pendingWinDialog = true;
    }
  }

  void _executeMove(int fromIndex, int toIndex) {
    setState(() {
      _gameState = _gameState.executeMove(fromIndex, toIndex);
    });

    if (_gameState.isWon) {
      _pendingWinDialog = true;
    }
  }

  void _onCorkAnimationComplete() {
    // Show win dialog after cork animation if game is won
    if (_pendingWinDialog && _gameState.isWon) {
      _pendingWinDialog = false;
      _showWinDialog();
    }
  }

  void _showWinDialog() async {
    await widget.gameProgress.completeLevel(widget.levelNumber);

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.tubeBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Level Complete!',
          style: TextStyle(color: AppColors.textPrimary),
          textAlign: TextAlign.center,
        ),
        content: Text(
          'You completed Level ${widget.levelNumber} in ${_gameState.moveHistory.length} moves!',
          style: const TextStyle(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _restartLevel();
            },
            child: const Text('Restart'),
          ),
          if (widget.levelNumber < LevelConfigs.totalLevels)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonPrimary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => GameScreen(
                      levelNumber: widget.levelNumber + 1,
                      gameProgress: widget.gameProgress,
                    ),
                  ),
                );
              },
              child: const Text('Next Level'),
            ),
        ],
      ),
    );
  }

  void _restartLevel() {
    setState(() {
      _initLevel();
    });
  }

  void _undo() {
    if (_isAnimating) return;
    final newState = _gameState.undo();
    if (newState != null) {
      setState(() {
        _gameState = newState;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.tubeBackground,
        title: Text(
          'Level ${widget.levelNumber}',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo, color: AppColors.textPrimary),
            onPressed: _gameState.moveHistory.isEmpty ? null : _undo,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
            onPressed: _restartLevel,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Stack(
            key: _gameAreaKey,
            children: [
              _buildTubes(),
              if (_isAnimating && _flyingBalls != null && _ballAnimations != null)
                ..._buildFlyingBalls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTubes() {
    final tubeCount = _gameState.tubes.length;
    final maxTubesPerRow = 5; // 6+ tubes go to two rows

    if (tubeCount <= maxTubesPerRow) {
      return _buildTubeRow(_gameState.tubes, 0);
    } else {
      // Split into two rows
      final firstRowCount = (tubeCount + 1) ~/ 2;
      final firstRow = _gameState.tubes.sublist(0, firstRowCount);
      final secondRow = _gameState.tubes.sublist(firstRowCount);

      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildTubeRow(firstRow, 0),
          const SizedBox(height: 24),
          _buildTubeRow(secondRow, firstRowCount),
        ],
      );
    }
  }

  Widget _buildTubeRow(List<Tube> tubes, int startIndex) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int i = 0; i < tubes.length; i++)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Dimensions.tubeSpacing / 2,
              ),
              child: TubeWidget(
                tube: tubes[i],
                isSelected: _gameState.selectedTubeIndex == startIndex + i,
                showError: _errorTubeIndex == startIndex + i,
                onTap: () => _onTubeTapped(startIndex + i),
                tubeIndex: startIndex + i,
                ballSlotKeys: _ballSlotKeys[startIndex + i],
                onCorkAnimationComplete: _onCorkAnimationComplete,
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildFlyingBalls() {
    final widgets = <Widget>[];
    for (int i = 0; i < _flyingBalls!.length; i++) {
      final ball = _flyingBalls![i];
      final animation = _ballAnimations![i];
      widgets.add(FlyingBall(
        ball: ball,
        position: animation.value,
      ));
    }
    return widgets;
  }
}
