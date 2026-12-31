import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'state/game_stats.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const GujaratiQuizApp());
}

class GujaratiQuizApp extends StatefulWidget {
  const GujaratiQuizApp({super.key});

  @override
  State<GujaratiQuizApp> createState() => _GujaratiQuizAppState();
}

class _GujaratiQuizAppState extends State<GujaratiQuizApp> {
  final GameStats _stats = GameStats();

  @override
  void dispose() {
    _stats.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'જ્ઞાન કસોટી',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.themeData,
      home: HomeScreen(stats: _stats),
    );
  }
}
