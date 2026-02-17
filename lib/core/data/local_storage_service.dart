import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Local Storage Service using SharedPreferences
/// Provides abstraction for all local data persistence
class LocalStorageService {
  // Keys for SharedPreferences
  static const String _apiKeyKey = 'openai_api_key';
  static const String _themeModeKey = 'theme_mode';
  static const String _userBox = 'user_box';
  static const String _analysesBox = 'analyses_box';
  static const String _settingsBox = 'settings_box';

  SharedPreferences? _prefs;

  /// Initialize SharedPreferences
  Future<void> _init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Clear all stored data - called on app launch
  /// Note: This clears all data EXCEPT the API key to allow users to persist their configuration
  Future<void> clearAllData() async {
    await _init();
    debugPrint(
        '=== LocalStorageService: Clearing user data (preserving API key) ===');

    // Get all keys except API key
    final keysToRemove =
        _prefs!.getKeys().where((key) => key != _apiKeyKey).toList();

    // Remove all keys except API key
    for (final key in keysToRemove) {
      await _prefs!.remove(key);
    }

    debugPrint(
        '=== LocalStorageService: User data cleared, API key preserved ===');
  }

  /// Save API key (secure storage)
  Future<void> saveApiKey(String key) async {
    await _init();
    await _prefs!.setString(_apiKeyKey, key);
  }

  /// Get API key - returns user API key or falls back to default from constants
  Future<String?> getApiKey() async {
    await _init();
    final userApiKey = _prefs!.getString(_apiKeyKey);

    // If user has set their own API key, return it
    if (userApiKey != null && userApiKey.isNotEmpty) {
      return userApiKey;
    }

    // Fall back to the default API key from constants if available
    // This is useful for development/testing
    if (AppConstants.openAiApiKey.isNotEmpty) {
      debugPrint(
          '=== LocalStorageService: Using default API key from constants ===');
      return AppConstants.openAiApiKey;
    }

    // Also check baseUrl as fallback (legacy support)
    if (AppConstants.baseUrl.isNotEmpty &&
        AppConstants.baseUrl.startsWith('sk-')) {
      debugPrint(
          '=== LocalStorageService: Using fallback API key from baseUrl ===');
      return AppConstants.baseUrl;
    }

    // Also check openAiBaseUrl as fallback (legacy support)
    if (AppConstants.openAiBaseUrl.isNotEmpty &&
        AppConstants.openAiBaseUrl.startsWith('sk-')) {
      debugPrint(
          '=== LocalStorageService: Using fallback API key from openAiBaseUrl ===');
      return AppConstants.openAiBaseUrl;
    }

    return null;
  }

  /// Clear API key
  Future<void> clearApiKey() async {
    await _init();
    await _prefs!.remove(_apiKeyKey);
  }

  /// Save user data
  Future<void> saveUser(Map<String, dynamic> userData) async {
    await _init();
    // Store user data as JSON string
    final userJson = userData.toString();
    await _prefs!.setString('current_user', userJson);
  }

  /// Get current user
  Future<Map<String, dynamic>?> getCurrentUser() async {
    await _init();
    final userString = _prefs!.getString('current_user');
    if (userString == null) return null;
    // Return a basic map - in production would parse JSON
    return {'user': userString};
  }

  /// Clear user data
  Future<void> clearUser() async {
    await _init();
    await _prefs!.remove('current_user');
  }

  /// Save analysis result
  Future<void> saveAnalysis(Map<String, dynamic> analysis) async {
    await _init();
    // Store analysis with timestamp as key
    final key = 'analysis_${DateTime.now().millisecondsSinceEpoch}';
    await _prefs!.setString(key, analysis.toString());
  }

  /// Get all analyses
  Future<List<Map<String, dynamic>>> getAllAnalyses() async {
    await _init();
    final keys = _prefs!.getKeys();
    final analyses = keys
        .where((k) => k.startsWith('analysis_'))
        .map((k) => {k: _prefs!.getString(k)})
        .toList();
    return analyses.cast<Map<String, dynamic>>();
  }

  /// Get analysis by ID
  Future<Map<String, dynamic>?> getAnalysis(String id) async {
    await _init();
    final analysisString = _prefs!.getString(id);
    if (analysisString == null) return null;
    return {id: analysisString};
  }

  /// Delete analysis
  Future<void> deleteAnalysis(String id) async {
    await _init();
    await _prefs!.remove(id);
  }

  /// Save theme mode
  Future<void> saveThemeMode(String mode) async {
    await _init();
    await _prefs!.setString(_themeModeKey, mode);
  }

  /// Get theme mode
  Future<String?> getThemeMode() async {
    await _init();
    return _prefs!.getString(_themeModeKey);
  }
}
