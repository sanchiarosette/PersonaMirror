import 'package:hive/hive.dart';

/// Analysis Repository - Handles persistence of analysis results
/// Simplified version without JSON serialization dependency
class AnalysisRepository {
  static const String _textAnalysisBox = 'text_analyses';
  static const String _speechAnalysisBox = 'speech_analyses';

  /// Save text analysis as JSON string
  Future<void> saveTextAnalysis(Map<String, dynamic> analysis) async {
    final box = await Hive.openBox<String>(_textAnalysisBox);
    final id = analysis['id']?.toString() ??
        DateTime.now().millisecondsSinceEpoch.toString();
    await box.put(id, analysis.toString());
  }

  /// Get all text analyses (returns raw data)
  Future<List<Map<String, dynamic>>> getTextAnalyses() async {
    final box = await Hive.openBox<String>(_textAnalysisBox);
    final analyses = <Map<String, dynamic>>[];

    for (final key in box.keys) {
      analyses.add({'id': key, 'data': box.get(key)});
    }
    return analyses;
  }

  /// Delete text analysis
  Future<void> deleteTextAnalysis(String id) async {
    final box = await Hive.openBox<String>(_textAnalysisBox);
    await box.delete(id);
  }

  /// Clear all text analyses
  Future<void> clearTextAnalyses() async {
    final box = await Hive.openBox<String>(_textAnalysisBox);
    await box.clear();
  }

  /// Save speech analysis
  Future<void> saveSpeechAnalysis(Map<String, dynamic> analysis) async {
    final box = await Hive.openBox<String>(_speechAnalysisBox);
    final id = analysis['id']?.toString() ??
        DateTime.now().millisecondsSinceEpoch.toString();
    await box.put(id, analysis.toString());
  }

  /// Get all speech analyses
  Future<List<Map<String, dynamic>>> getSpeechAnalyses() async {
    final box = await Hive.openBox<String>(_speechAnalysisBox);
    final analyses = <Map<String, dynamic>>[];

    for (final key in box.keys) {
      analyses.add({'id': key, 'data': box.get(key)});
    }
    return analyses;
  }

  /// Delete speech analysis
  Future<void> deleteSpeechAnalysis(String id) async {
    final box = await Hive.openBox<String>(_speechAnalysisBox);
    await box.delete(id);
  }

  /// Clear all speech analyses
  Future<void> clearSpeechAnalyses() async {
    final box = await Hive.openBox<String>(_speechAnalysisBox);
    await box.clear();
  }

  /// Clear all analyses
  Future<void> clearAllAnalyses() async {
    await clearTextAnalyses();
    await clearSpeechAnalyses();
  }

  /// Get total analysis count
  Future<int> getTotalAnalysisCount() async {
    final textBox = await Hive.openBox<String>(_textAnalysisBox);
    final speechBox = await Hive.openBox<String>(_speechAnalysisBox);
    return textBox.length + speechBox.length;
  }
}
