import 'dart:async';
import 'dart:math';

import '../entities/speech_analysis.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';

/// Speech Analysis Service
/// Handles speech-to-text conversion and speech pattern analysis
class SpeechAnalysisService {
  final SpeechToTextService _speechService;
  final SpeechMetricsAnalyzer _metricsAnalyzer;

  SpeechAnalysisService({
    SpeechToTextService? speechService,
    SpeechMetricsAnalyzer? metricsAnalyzer,
  }) : _speechService = speechService ?? SpeechToTextService(),
       _metricsAnalyzer = metricsAnalyzer ?? SpeechMetricsAnalyzer();

  /// Start recording and speech recognition
  Future<SpeechAnalysisResult> analyzeSpeech({
    required String prompt,
    Function(String transcript)? onTranscript,
    Function(Duration duration)? onDurationUpdate,
  }) async {
    try {
      // Start recording
      await _speechService.startListening(
        onResult: (result) {
          onTranscript?.call(result.finalTranscript);
        },
        onDuration: onDurationUpdate,
      );

      // Wait for recording to complete
      final transcript = await _speechService.waitForCompletion();
      final duration = _speechService.getRecordingDuration();

      // Validate minimum duration
      if (duration.inSeconds < AppConstants.minRecordingDurationSeconds) {
        throw AnalysisFailure.recordingTooShort(
          AppConstants.minRecordingDurationSeconds.toString(),
        );
      }

      // Analyze speech metrics
      final metrics = await _metricsAnalyzer.analyzeSpeech(
        transcript: transcript,
        duration: duration,
      );

      // Generate quality scores
      final qualityMetrics = await _metricsAnalyzer.calculateQualityScores(
        metrics,
      );

      // Get text analysis ID (would be from NLP service in production)
      final textAnalysisId = 'text_${DateTime.now().millisecondsSinceEpoch}';

      return SpeechAnalysisResult(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        transcript: transcript,
        analyzedAt: DateTime.now(),
        recordingDuration: duration,
        speakingMetrics: metrics,
        qualityMetrics: qualityMetrics,
        textAnalysisId: textAnalysisId,
      );
    } catch (e) {
      if (e is SpeechFailure) rethrow;
      if (e is AnalysisFailure) rethrow;
      throw SpeechFailure(message: 'Speech analysis failed: $e');
    }
  }

  /// Stop current recording
  Future<void> stopRecording() async {
    await _speechService.stopListening();
  }

  /// Check if speech recognition is available
  Future<bool> isAvailable() async {
    return _speechService.isAvailable();
  }

  /// Check recording permission
  Future<bool> hasPermission() async {
    return _speechService.hasPermission();
  }
}

/// Speech-to-Text Service wrapper
/// Abstracts platform-specific speech recognition
class SpeechToTextService {
  // In production, this would integrate with speech_to_text package
  // For now, provides the interface contract
  bool _isListening = false;
  String _currentTranscript = '';
  Duration _recordingDuration = Duration.zero;
  DateTime? _startTime;

  Future<void> startListening({
    required Function(SpeechRecognitionResult result) onResult,
    Function(Duration duration)? onDuration,
    Function(String error)? onError,
  }) async {
    // Placeholder for actual speech_to_text implementation
    _isListening = true;
    _currentTranscript = '';
    _startTime = DateTime.now();
  }

  Future<String> waitForCompletion() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _currentTranscript;
  }

  Future<void> stopListening() async {
    _isListening = false;
    _recordingDuration = DateTime.now().difference(
      _startTime ?? DateTime.now(),
    );
  }

  Duration getRecordingDuration() => _recordingDuration;

  bool get isListening => _isListening;

  Future<bool> isAvailable() async {
    return true;
  }

  Future<bool> hasPermission() async {
    return true;
  }
}

/// Speech recognition result
class SpeechRecognitionResult {
  final String finalTranscript;
  final String intermediateTranscript;
  final double confidence;
  final bool isFinal;

  const SpeechRecognitionResult({
    required this.finalTranscript,
    required this.intermediateTranscript,
    required this.confidence,
    required this.isFinal,
  });
}

/// Speech Metrics Analyzer
/// Analyzes speech patterns from transcript and timing
class SpeechMetricsAnalyzer {
  static const List<String> _fillerWords = [
    'um',
    'uh',
    'like',
    'you know',
    'basically',
    'actually',
    'literally',
    'so',
    'right',
    'okay',
    'well',
    'I mean',
  ];

  Future<SpeakingMetrics> analyzeSpeech({
    required String transcript,
    required Duration duration,
  }) async {
    final words = transcript
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final wordCount = words.length;
    final wordsPerMinute = duration.inSeconds > 0
        ? ((wordCount / duration.inSeconds) * 60).toDouble()
        : 0.0;

    final fillerWordCounts = <String, int>{};
    int totalFillerCount = 0;
    final transcriptLower = transcript.toLowerCase();

    for (final filler in _fillerWords) {
      final count = _countOccurrences(transcriptLower, filler);
      if (count > 0) {
        fillerWordCounts[filler] = count;
        totalFillerCount += count;
      }
    }

    final fillerPercentage = wordCount > 0
        ? ((totalFillerCount / wordCount) * 100).toDouble()
        : 0.0;

    final repetitions = _detectRepetitions(words);
    final repeatedWordCount = repetitions.fold<int>(
      0,
      (sum, r) => sum + (r.count - 1),
    );

    final totalPauses = _estimatePauseCount(transcript);
    final averagePauseDuration = Duration(milliseconds: 500);

    return SpeakingMetrics(
      wordsPerMinute: wordsPerMinute,
      totalWords: wordCount,
      totalPauses: totalPauses,
      totalPauseDuration: Duration(milliseconds: totalPauses * 500),
      averagePauseDuration: averagePauseDuration,
      fillerWordCount: totalFillerCount,
      fillerWordBreakdown: fillerWordCounts,
      fillerWordPercentage: fillerPercentage,
      repeatedWordCount: repeatedWordCount,
      repetitions: repetitions,
    );
  }

  Future<SpeechQualityMetrics> calculateQualityScores(
    SpeakingMetrics metrics,
  ) async {
    final pacingScore = _calculatePacingScore(metrics.wordsPerMinute);
    final fillerWordScore = _calculateFillerWordScore(
      metrics.fillerWordPercentage,
    );
    final pauseScore = 75.0;
    final repetitionScore = _calculateRepetitionScore(
      metrics.repeatedWordCount,
      metrics.totalWords,
    );

    final positiveObservations = <String>[];
    final areasForImprovement = <String>[];

    if (pacingScore > 70) {
      positiveObservations.add('Good speaking pace');
    } else if (pacingScore < 50) {
      areasForImprovement.add('Try to slow down your speaking pace');
    }

    if (fillerWordScore > 80) {
      positiveObservations.add('Minimal filler words');
    } else if (fillerWordScore < 50) {
      areasForImprovement.add('Reduce use of filler words like "um" and "uh"');
    }

    final overallFeedback = _generateOverallFeedback(
      pacingScore,
      fillerWordScore,
      pauseScore,
      repetitionScore,
    );

    return SpeechQualityMetrics(
      pacingScore: pacingScore,
      fillerWordScore: fillerWordScore,
      pauseScore: pauseScore,
      repetitionScore: repetitionScore,
      positiveObservations: positiveObservations,
      areasForImprovement: areasForImprovement,
      overallFeedback: overallFeedback,
    );
  }

  int _countOccurrences(String text, String word) {
    final regex = RegExp(r'\b${RegExp.escape(word)}\b', caseSensitive: false);
    return regex.allMatches(text).length;
  }

  List<RepetitionInstance> _detectRepetitions(List<String> words) {
    final wordCounts = <String, List<int>>{};

    for (int i = 0; i < words.length; i++) {
      final word = words[i].toLowerCase();
      if (word.length > 3) {
        wordCounts.putIfAbsent(word, () => []).add(i);
      }
    }

    return wordCounts.entries
        .where((e) => e.value.length >= 2)
        .map(
          (e) => RepetitionInstance(
            word: e.key,
            count: e.value.length,
            positions: e.value,
          ),
        )
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count));
  }

  int _estimatePauseCount(String transcript) {
    final pauseIndicators = RegExp(r'[,.;:!?]').allMatches(transcript).length;
    return max(pauseIndicators, 2);
  }

  double _calculatePacingScore(double wpm) {
    if (wpm >= 120 && wpm <= 150) return 100;
    if (wpm < 120) return (wpm / 120) * 100;
    if (wpm > 150) return max(100 - ((wpm - 150) / 10) * 10, 40);
    return 50;
  }

  double _calculateFillerWordScore(double percentage) {
    if (percentage <= 2) return 100;
    if (percentage >= 10) return 0;
    return 100 - ((percentage - 2) / 8) * 100;
  }

  double _calculateRepetitionScore(int repeatedCount, int totalWords) {
    if (totalWords == 0) return 100;
    final repetitionRate = (repeatedCount / totalWords) * 100;
    if (repetitionRate <= 2) return 100;
    if (repetitionRate >= 15) return 40;
    return 100 - ((repetitionRate - 2) / 13) * 60;
  }

  String _generateOverallFeedback(
    double pacing,
    double filler,
    double pause,
    double repetition,
  ) {
    final avg = (pacing + filler + pause + repetition) / 4;
    if (avg >= 80) {
      return 'Excellent speech delivery. You maintain a good pace with minimal filler words.';
    } else if (avg >= 60) {
      return 'Good overall delivery with room for minor improvements.';
    } else {
      return 'Focus on reducing filler words and maintaining a consistent pace.';
    }
  }
}
