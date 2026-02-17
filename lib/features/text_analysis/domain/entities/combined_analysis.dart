import 'dart:math';

import 'text_analysis.dart';

/// Combined analysis result merging text and speech insights
/// This is the final output presented to users
class CombinedAnalysis {
  final String id;
  final String userId;
  final DateTime analyzedAt;
  final String prompt; // The question/topic analyzed

  // Source data
  final String? originalText;
  final String? transcript;

  // Individual analyses
  final TextAnalysisSummary? textAnalysis;
  final SpeechAnalysisSummary? speechAnalysis;

  // Combined scores (0-100)
  final CombinedScores scores;

  // AI-generated insights
  final CommunicationProfile profile;
  final List<ImprovementTip> improvements;
  final List<String> strengths;

  // AI-generated follow-up suggestions
  final List<FollowUpQuestion> followUpQuestions;

  const CombinedAnalysis({
    required this.id,
    required this.userId,
    required this.analyzedAt,
    required this.prompt,
    this.originalText,
    this.transcript,
    this.textAnalysis,
    this.speechAnalysis,
    required this.scores,
    required this.profile,
    required this.improvements,
    required this.strengths,
    required this.followUpQuestions,
  });

  /// Generate a simple ID
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        Random().nextInt(1000).toString();
  }

  /// Factory to create from text-only analysis
  factory CombinedAnalysis.fromTextAnalysis({
    required String userId,
    required String prompt,
    required String text,
    required TextAnalysisSummary textSummary,
  }) {
    return CombinedAnalysis(
      id: generateId(),
      userId: userId,
      analyzedAt: DateTime.now(),
      prompt: prompt,
      originalText: text,
      transcript: null,
      textAnalysis: textSummary,
      speechAnalysis: null,
      scores: CombinedScores(
        overallScore: textSummary.overallScore,
        clarityScore: textSummary.clarityScore,
        confidenceScore: textSummary.confidenceScore,
        leadershipScore: textSummary.leadershipScore,
        emotionalToneScore: textSummary.toneScore,
        speakingScore: null,
        vocalScore: null,
      ),
      profile: CommunicationProfile(
        type: textSummary.tone,
        description: textSummary.toneDescription,
        keyTraits: [],
      ),
      improvements: textSummary.improvements
          .map((tip) => ImprovementTip(tip, Priority.medium))
          .toList(),
      strengths: textSummary.strengths,
      followUpQuestions: [],
    );
  }

  /// Factory to create from speech-only analysis
  factory CombinedAnalysis.fromSpeechAnalysis({
    required String userId,
    required String prompt,
    required String transcript,
    required SpeechAnalysisSummary speechSummary,
  }) {
    return CombinedAnalysis(
      id: generateId(),
      userId: userId,
      analyzedAt: DateTime.now(),
      prompt: prompt,
      originalText: null,
      transcript: transcript,
      textAnalysis: null,
      speechAnalysis: speechSummary,
      scores: CombinedScores(
        overallScore: speechSummary.overallScore,
        clarityScore: null,
        confidenceScore: null,
        leadershipScore: null,
        emotionalToneScore: null,
        speakingScore: speechSummary.speakingScore,
        vocalScore: speechSummary.vocalQualityScore,
      ),
      profile: CommunicationProfile(
        type: Tone.neutral,
        description: 'Speech-based analysis',
        keyTraits: [],
      ),
      improvements: speechSummary.improvements
          .map((tip) => ImprovementTip(tip, Priority.medium))
          .toList(),
      strengths: speechSummary.strengths,
      followUpQuestions: [],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CombinedAnalysis &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Simplified text analysis for combined result
class TextAnalysisSummary {
  final double overallScore;
  final double clarityScore;
  final double confidenceScore;
  final double leadershipScore;
  final double toneScore; // Emotional tone
  final Tone tone;
  final String toneDescription;
  final List<String> strengths;
  final List<String> improvements;
  final double vocabularyScore;

  const TextAnalysisSummary({
    required this.overallScore,
    required this.clarityScore,
    required this.confidenceScore,
    required this.leadershipScore,
    required this.toneScore,
    required this.tone,
    required this.toneDescription,
    required this.strengths,
    required this.improvements,
    required this.vocabularyScore,
  });
}

/// Simplified speech analysis for combined result
class SpeechAnalysisSummary {
  final double overallScore;
  final double speakingScore;
  final double vocalQualityScore;
  final double pacingScore;
  final double fillerWordScore;
  final List<String> strengths;
  final List<String> improvements;
  final String feedback;

  const SpeechAnalysisSummary({
    required this.overallScore,
    required this.speakingScore,
    required this.vocalQualityScore,
    required this.pacingScore,
    required this.fillerWordScore,
    required this.strengths,
    required this.improvements,
    required this.feedback,
  });
}

/// Combined scores for display
class CombinedScores {
  final double overallScore;
  final double? clarityScore;
  final double? confidenceScore;
  final double? leadershipScore;
  final double? emotionalToneScore;
  final double? speakingScore;
  final double? vocalScore;

  const CombinedScores({
    required this.overallScore,
    this.clarityScore,
    this.confidenceScore,
    this.leadershipScore,
    this.emotionalToneScore,
    this.speakingScore,
    this.vocalScore,
  });

  /// Get all non-null scores as a list
  List<MapEntry<String, double>> getAllScores() {
    return [
      if (clarityScore != null) MapEntry('Clarity', clarityScore!),
      if (confidenceScore != null) MapEntry('Confidence', confidenceScore!),
      if (leadershipScore != null) MapEntry('Leadership', leadershipScore!),
      if (emotionalToneScore != null)
        MapEntry('Emotional Tone', emotionalToneScore!),
      if (speakingScore != null) MapEntry('Speaking', speakingScore!),
      if (vocalScore != null) MapEntry('Vocal', vocalScore!),
    ];
  }
}

/// Communication personality profile
class CommunicationProfile {
  final Tone type;
  final String description;
  final List<String> keyTraits;

  const CommunicationProfile({
    required this.type,
    required this.description,
    required this.keyTraits,
  });
}

/// Improvement tip with priority
class ImprovementTip {
  final String tip;
  final Priority priority;

  const ImprovementTip(this.tip, this.priority);
}

/// Priority levels for improvements
enum Priority {
  high,
  medium,
  low;

  factory Priority.fromString(String value) {
    return switch (value.toLowerCase()) {
      'high' => high,
      'low' => low,
      _ => medium,
    };
  }
}

/// AI-generated follow-up question
class FollowUpQuestion {
  final String question;
  final String category;
  final Difficulty difficulty;

  const FollowUpQuestion({
    required this.question,
    required this.category,
    required this.difficulty,
  });
}

/// Difficulty level for follow-up questions
enum Difficulty {
  easy,
  medium,
  hard;

  factory Difficulty.fromString(String value) {
    return switch (value.toLowerCase()) {
      'easy' => easy,
      'hard' => hard,
      _ => medium,
    };
  }
}
