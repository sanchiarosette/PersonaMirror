/// Represents the result of text analysis
/// Contains all NLP metrics and scores for written communication
class TextAnalysisResult {
  final String id;
  final String text;
  final DateTime analyzedAt;

  // Core metrics
  final Tone tone;
  final double clarityScore;
  final double confidenceScore;
  final double leadershipScore;
  final double vocabularyRichness;
  final GrammarAnalysis grammarAnalysis;

  // Personality insights (new features)
  final PersonalityInsights personalityInsights;

  // Detailed breakdowns
  final List<String> strengths;
  final List<String> improvements;
  final List<SentimentSegment> sentimentSegments;

  const TextAnalysisResult({
    required this.id,
    required this.text,
    required this.analyzedAt,
    required this.tone,
    required this.clarityScore,
    required this.confidenceScore,
    required this.leadershipScore,
    required this.vocabularyRichness,
    required this.grammarAnalysis,
    required this.personalityInsights,
    required this.strengths,
    required this.improvements,
    required this.sentimentSegments,
  });

  /// Overall communication score (weighted average of key metrics)
  double get overallScore {
    return (clarityScore * 0.20 +
            confidenceScore * 0.20 +
            leadershipScore * 0.20 +
            personalityInsights.positivityScore * 0.15 +
            grammarAnalysis.score * 0.15 +
            vocabularyRichness * 0.10) /
        1.0;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TextAnalysisResult &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          text == other.text &&
          analyzedAt == other.analyzedAt;

  @override
  int get hashCode => Object.hash(id, text, analyzedAt);
}

/// Personality insights for communication analysis
class PersonalityInsights {
  /// Positivity percentage (0-100)
  /// Higher = more positive language
  final double positivityScore;

  /// Overthinking indicator (0-100)
  /// Higher = more overthinking patterns detected
  /// Based on: complex sentence structures, hesitation words, repetitive thoughts
  final double overthinkingIndicator;

  /// Risk tendency score (0-100)
  /// Higher = more risk-averse language
  /// Lower = more risk-taking language
  final double riskTendency;

  /// Emotional stability score (0-100)
  final double emotionalStability;

  /// Openness score (0-100)
  /// Measures openness to new experiences/ideas
  final double openness;

  const PersonalityInsights({
    required this.positivityScore,
    required this.overthinkingIndicator,
    required this.riskTendency,
    required this.emotionalStability,
    required this.openness,
  });

  /// Factory to create empty personality insights - throws error if used
  /// All values must be provided by API response
  factory PersonalityInsights.empty() {
    throw UnimplementedError(
        'PersonalityInsights.empty() should not be used - API response required');
  }

  /// Factory to create from API response
  factory PersonalityInsights.fromMap(Map<String, dynamic> map) {
    return PersonalityInsights(
      positivityScore: (map['positivity_score'] ?? 50.0).toDouble(),
      overthinkingIndicator: (map['overthinking_indicator'] ?? 0.0).toDouble(),
      riskTendency: (map['risk_tendency'] ?? 50.0).toDouble(),
      emotionalStability: (map['emotional_stability'] ?? 50.0).toDouble(),
      openness: (map['openness'] ?? 50.0).toDouble(),
    );
  }

  /// Get positivity as percentage string
  String get positivityPercentage => '${positivityScore.round()}%';

  /// Get overthinking level description
  String get overthinkingLevel {
    if (overthinkingIndicator < 20) return 'Minimal';
    if (overthinkingIndicator < 40) return 'Low';
    if (overthinkingIndicator < 60) return 'Moderate';
    if (overthinkingIndicator < 80) return 'High';
    return 'Very High';
  }

  /// Get risk tendency description
  String get riskTendencyLabel {
    if (riskTendency < 30) return 'Risk Taker';
    if (riskTendency < 50) return 'Moderate';
    if (riskTendency < 70) return 'Cautious';
    return 'Risk Averse';
  }

  /// Get overall personality summary
  String get summary {
    return 'Positivity: $positivityPercentage | '
        'Overthinking: $overthinkingLevel | '
        'Risk: $riskTendencyLabel';
  }
}

/// Tone classification for the text
enum Tone {
  positive,
  negative,
  neutral,
  mixed;

  factory Tone.fromString(String value) {
    return switch (value.toLowerCase()) {
      'positive' => positive,
      'negative' => negative,
      'mixed' => mixed,
      _ => neutral,
    };
  }

  String get displayName => switch (this) {
        positive => 'Positive',
        negative => 'Negative',
        neutral => 'Neutral',
        mixed => 'Mixed',
      };
}

/// Grammar analysis results
class GrammarAnalysis {
  final double score;
  final int errorCount;
  final List<GrammarIssue> issues;

  const GrammarAnalysis({
    required this.score,
    required this.errorCount,
    required this.issues,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GrammarAnalysis &&
          runtimeType == other.runtimeType &&
          score == other.score &&
          errorCount == other.errorCount;

  @override
  int get hashCode => Object.hash(score, errorCount);
}

/// Individual grammar issue
class GrammarIssue {
  final String type;
  final String description;
  final int startIndex;
  final int endIndex;
  final String suggestion;

  const GrammarIssue({
    required this.type,
    required this.description,
    required this.startIndex,
    required this.endIndex,
    required this.suggestion,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GrammarIssue &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          description == other.description;

  @override
  int get hashCode => Object.hash(type, description);
}

/// Sentiment segment for detailed analysis
class SentimentSegment {
  final String text;
  final double sentimentScore; // -1 to 1
  final Tone tone;

  const SentimentSegment({
    required this.text,
    required this.sentimentScore,
    required this.tone,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SentimentSegment &&
          runtimeType == other.runtimeType &&
          text == other.text &&
          sentimentScore == other.sentimentScore;

  @override
  int get hashCode => Object.hash(text, sentimentScore);
}
