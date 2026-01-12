import 'package:flutter/material.dart';
import '../models/models.dart';
import '../constants/colors.dart';
import '../services/services.dart';
import '../main.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  final GameProgress gameProgress;

  const LevelSelectScreen({
    super.key,
    required this.gameProgress,
  });

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> with RouteAware {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Subscribe to route observer (safely)
    final route = ModalRoute.of(context);
    if (route != null) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    // Called when returning to this screen from another screen
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.tubeBackground,
        title: const Text(
          'Ball Sort Puzzle',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Select Level',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1,
                  ),
                  itemCount: LevelConfigs.totalLevels,
                  itemBuilder: (context, index) {
                    final levelNumber = index + 1;
                    final isUnlocked =
                        widget.gameProgress.isLevelUnlocked(levelNumber);

                    return _LevelButton(
                      levelNumber: levelNumber,
                      isUnlocked: isUnlocked,
                      onTap: isUnlocked
                          ? () => _navigateToLevel(levelNumber)
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToLevel(int levelNumber) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => GameScreen(
          levelNumber: levelNumber,
          gameProgress: widget.gameProgress,
        ),
      ),
    );
  }
}

class _LevelButton extends StatelessWidget {
  final int levelNumber;
  final bool isUnlocked;
  final VoidCallback? onTap;

  const _LevelButton({
    required this.levelNumber,
    required this.isUnlocked,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isUnlocked
          ? AppColors.buttonSecondary
          : AppColors.tubeBorder.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isUnlocked
                  ? AppColors.tubeSelected.withValues(alpha: 0.5)
                  : Colors.transparent,
              width: 2,
            ),
          ),
          child: Center(
            child: isUnlocked
                ? Text(
                    '$levelNumber',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : const Icon(
                    Icons.lock,
                    color: AppColors.textSecondary,
                    size: 24,
                  ),
          ),
        ),
      ),
    );
  }
}
