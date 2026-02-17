import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/data/local_storage_service.dart';
import 'core/services/session_clear_service.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/register_page.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/dashboard/presentation/dashboard_screen.dart';
import 'features/text_analysis/presentation/text_analysis_screen.dart';
import 'features/speech_analysis/presentation/speech_analysis_screen.dart';
import 'features/history/presentation/history_screen.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/profile/presentation/profile_screen.dart';

/// Main entry point for PersonaMirror AI application
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Clear all local storage on app launch - ensures fresh start
  debugPrint('=== App Launch: Clearing all data ===');

  // Clear SharedPreferences
  final storageService = LocalStorageService();
  await storageService.clearAllData();

  // Clear Hive boxes
  await SessionClearService.clearAllSessionData();

  debugPrint('=== App Launch: All data cleared ===');

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const PersonaMirrorApp());
}

/// Root application widget
class PersonaMirrorApp extends StatefulWidget {
  const PersonaMirrorApp({super.key});

  @override
  State<PersonaMirrorApp> createState() => _PersonaMirrorAppState();
}

class _PersonaMirrorAppState extends State<PersonaMirrorApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: const LoginPage(),
      routes: {
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        '/home': (_) => const HomeScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        '/text-analysis': (_) => const TextAnalysisScreen(),
        '/speech-analysis': (_) => const SpeechAnalysisScreen(),
        '/history': (_) => const HistoryScreen(),
        '/settings': (_) => const SettingsScreen(),
        '/profile': (_) => const ProfileScreen(),
      },
    );
  }
}
