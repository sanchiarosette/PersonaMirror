/// Application-wide constants and configuration values
class AppConstants {
  // App Info
  static const String appName = 'PersonaMirror AI';
  static const String appVersion = '1.0.0';

  // API Configuration
  // NOTE: In production, use secure storage for API keys
  // Use environment variables or secure key management services
  static const String baseUrl = '';
  static const String openAiApiKey = '';

  // OpenAI Configuration
  static const String openAiBaseUrl = 'https://api.openai.com/v1';
  static const String openAiModel = 'gpt-4';
  static const int openAiMaxTokens = 2000;
  static const double openAiTemperature = 0.3;

  // Speech Configuration
  static const int maxRecordingDurationSeconds = 300; // 5 minutes
  static const int minRecordingDurationSeconds = 3;
  static const String speechToTextLanguage = 'en-US';

  // Analysis Configuration
  static const double minScoreThreshold = 0.0;
  static const double maxScoreThreshold = 100.0;
  static const int maxTextLength = 10000;
  static const int minTextLength = 10;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  static const double smallBorderRadius = 8.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // Hive Box Names
  static const String analysesBox = 'analyses_box';
  static const String userSettingsBox = 'user_settings_box';
  static const String sessionBox = 'session_box';

  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const String emailRegex = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
}
