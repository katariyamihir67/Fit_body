import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: const FitBodyApp(),
    ),
  );
}

class AppState extends ChangeNotifier {
  // We will manage global states here (like bottom nav index)
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  void setIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }
}

class FitBodyApp extends StatelessWidget {
  const FitBodyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fit Body',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme, // Using our defined Dark Theme
      home: const SplashScreen(),
    );
  }
}
