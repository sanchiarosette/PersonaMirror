import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Session Clear Service
/// Handles clearing all user data on login to ensure fresh session
class SessionClearService {
  // Hive box names
  static const String _textAnalysisBox = 'text_analyses';
  static const String _speechAnalysisBox = 'speech_analyses';
  static const String _userBox = 'user_box';
  static const String _analysesBox = 'analyses_box';
  static const String _settingsBox = 'settings_box';

  /// Clear all session data on login
  /// This ensures the app behaves like a fresh install after login
  static Future<void> clearAllSessionData() async {
    try {
      // 1. Clear all Hive boxes
      await _clearAllHiveBoxes();

      // 2. Clear SharedPreferences
      await _clearSharedPreferences();

      // 3. Clear any cached data
      await _clearCache();
    } catch (e) {
      // Log error but don't throw - we still want to navigate
      print('Error clearing session data: $e');
    }
  }

  /// Clear all Hive boxes
  static Future<void> _clearAllHiveBoxes() async {
    try {
      // Clear text analyses box
      if (Hive.isBoxOpen(_textAnalysisBox)) {
        await Hive.box(_textAnalysisBox).clear();
      } else {
        final box = await Hive.openBox<String>(_textAnalysisBox);
        await box.clear();
      }

      // Clear speech analyses box
      if (Hive.isBoxOpen(_speechAnalysisBox)) {
        await Hive.box(_speechAnalysisBox).clear();
      } else {
        final box = await Hive.openBox<String>(_speechAnalysisBox);
        await box.clear();
      }

      // Clear user box
      if (Hive.isBoxOpen(_userBox)) {
        await Hive.box(_userBox).clear();
      }

      // Clear analyses box
      if (Hive.isBoxOpen(_analysesBox)) {
        await Hive.box(_analysesBox).clear();
      }

      // Clear settings box
      if (Hive.isBoxOpen(_settingsBox)) {
        await Hive.box(_settingsBox).clear();
      }
    } catch (e) {
      print('Error clearing Hive boxes: $e');
    }
  }

  /// Clear SharedPreferences
  static Future<void> _clearSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Clear all keys but keep onboarding completed status if needed
      // For fresh login, we clear everything including onboarding
      await prefs.clear();
    } catch (e) {
      print('Error clearing SharedPreferences: $e');
    }
  }

  /// Clear any cached data
  static Future<void> _clearCache() async {
    try {
      // Clear any image caches or temporary files
      // This is a placeholder - add more cache clearing as needed
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }

  /// Clear analysis results only (for new analysis submission)
  static Future<void> clearAnalysisResults() async {
    try {
      // Clear text analyses
      if (Hive.isBoxOpen(_textAnalysisBox)) {
        await Hive.box(_textAnalysisBox).clear();
      } else {
        final box = await Hive.openBox<String>(_textAnalysisBox);
        await box.clear();
      }

      // Clear speech analyses
      if (Hive.isBoxOpen(_speechAnalysisBox)) {
        await Hive.box(_speechAnalysisBox).clear();
      } else {
        final box = await Hive.openBox<String>(_speechAnalysisBox);
        await box.clear();
      }

      // Clear analyses box
      if (Hive.isBoxOpen(_analysesBox)) {
        await Hive.box(_analysesBox).clear();
      }
    } catch (e) {
      print('Error clearing analysis results: $e');
    }
  }
}
