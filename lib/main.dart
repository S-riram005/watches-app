import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AureliusWatchApp());
}

/// Root widget that wires up our in-memory AppState and luxury Material 3 theme.
class AureliusWatchApp extends StatefulWidget {
  const AureliusWatchApp({super.key});

  @override
  State<AureliusWatchApp> createState() => _AureliusWatchAppState();
}

class _AureliusWatchAppState extends State<AureliusWatchApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _appState,
      child: MaterialApp(
        title: 'Aurelius Watches',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
