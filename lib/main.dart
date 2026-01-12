import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'constants/colors.dart';
import 'services/services.dart';
import 'screens/screens.dart';

// Global route observer for detecting route changes
final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize game progress
  final gameProgress = GameProgress();
  await gameProgress.init();

  runApp(BallSortApp(gameProgress: gameProgress));
}

class BallSortApp extends StatelessWidget {
  final GameProgress gameProgress;

  const BallSortApp({
    super.key,
    required this.gameProgress,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ball Sort Puzzle',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [routeObserver],
      theme: ThemeData(
        colorScheme: ColorScheme.dark(
          primary: AppColors.buttonPrimary,
          secondary: AppColors.buttonSecondary,
          surface: AppColors.tubeBackground,
        ),
        useMaterial3: true,
      ),
      home: LevelSelectScreen(gameProgress: gameProgress),
    );
  }
}
