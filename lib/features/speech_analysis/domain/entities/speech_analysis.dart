/// Represents the result of speech analysis
/// Contains metrics for spoken communication patterns
class SpeechAnalysisResult {
  final String id;
  final String transcript;
  final DateTime analyzedAt;
  final Duration recordingDuration;

  // Speech pattern metrics
  final SpeakingMetrics speakingMetrics;
  final SpeechQualityMetrics qualityMetrics;

  // Transcribed text analysis (reuses text analysis entities)
  final String textAnalysisId;

  const SpeechAnalysisResult({
    required this.id,
    required this.transcript,
    required this.analyzedAt,
    required this.recordingDuration,
    required this.speakingMetrics,
    required this.qualityMetrics,
    required this.textAnalysisId,
  });

  /// Overall speech score based on speaking patterns
  double get speakingScore {
    return (qualityMetrics.fillerWordScore * 0.30 +
            qualityMetrics.pacingScore * 0.25 +
            qualityMetrics.pauseScore * 0.20 +
            qualityMetrics.repetitionScore * 0.25) /
        1.0;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpeechAnalysisResult &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          transcript == other.transcript &&
          analyzedAt == other.analyzedAt;

  @override
  int get hashCode => Object.hash(id, transcript, analyzedAt);
}

/// Speaking metrics extracted from audio
class SpeakingMetrics {
  final double wordsPerMinute;
  final int totalWords;
  final int totalPauses;
  final Duration totalPauseDuration;
  final Duration averagePauseDuration;

  // Filler word analysis
  final int fillerWordCount;
  final Map<String, int> fillerWordBreakdown;
  final double fillerWordPercentage;

  // Repetition analysis
  final int repeatedWordCount;
  final List<RepetitionInstance> repetitions;

  const SpeakingMetrics({
    required this.wordsPerMinute,
    required this.totalWords,
    required this.totalPauses,
    required this.totalPauseDuration,
    required this.averagePauseDuration,
    required this.fillerWordCount,
    required this.fillerWordBreakdown,
    required this.fillerWordPercentage,
    required this.repeatedWordCount,
    required this.repetitions,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpeakingMetrics &&
          runtimeType == other.runtimeType &&
          wordsPerMinute == other.wordsPerMinute &&
          totalWords == other.totalWords;

  @override
  int get hashCode => Object.hash(wordsPerMinute, totalWords);
}

/// Quality metrics based on speaking patterns
class SpeechQualityMetrics {
  // Scores (0-100)
  final double pacingScore; // Optimal speaking speed
  final double fillerWordScore; // Lower filler words = higher score
  final double pauseScore; // Appropriate pauses vs awkward silences
  final double repetitionScore; // Less repetition = higher score

  // Feedback
  final List<String> positiveObservations;
  final List<String> areasForImprovement;
  final String overallFeedback;

  const SpeechQualityMetrics({
    required this.pacingScore,
    required this.fillerWordScore,
    required this.pauseScore,
    required this.repetitionScore,
    required this.positiveObservations,
    required this.areasForImprovement,
    required this.overallFeedback,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpeechQualityMetrics &&
          runtimeType == other.runtimeType &&
          pacingScore == other.pacingScore &&
          fillerWordScore == other.fillerWordScore;

  @override
  int get hashCode => Object.hash(pacingScore, fillerWordScore);
}

/// Instance of word repetition
class RepetitionInstance {
  final String word;
  final int count;
  final List<int> positions;

  const RepetitionInstance({
    required this.word,
    required this.count,
    required this.positions,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RepetitionInstance &&
          runtimeType == other.runtimeType &&
          word == other.word &&
          count == other.count;

  @override
  int get hashCode => Object.hash(word, count);
}

/// Recording state for UI management
enum RecordingState {
  idle,
  preparing,
  recording,
  processing,
  completed,
  error;

  factory RecordingState.fromString(String value) {
    return switch (value.toLowerCase()) {
      'preparing' => preparing,
      'recording' => recording,
      'processing' => processing,
      'completed' => completed,
      'error' => error,
      _ => idle,
    };
  }
}
