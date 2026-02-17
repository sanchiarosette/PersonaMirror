import 'dart:convert';
import 'dart:io';
import '../error/failures.dart';

/// OpenAI API Service for advanced AI-powered personality analysis
/// Uses GPT models for deep text understanding and personality insights
class OpenAIService {
  final String _apiKey;
  final String _baseUrl;
  final String _model;

  OpenAIService({
    String? apiKey,
    String? baseUrl,
    String? model,
  })  : _apiKey = apiKey ?? '',
        _baseUrl = baseUrl ?? 'https://api.openai.com/v1',
        _model = model ?? 'gpt-4';

  // ============ PERSONALITY ANALYSIS PROMPTS ============

  static const String _personalitySystemPrompt = '''
You are an expert personality analyst AI. Analyze the given text and provide detailed personality insights based on communication patterns.
Consider: tone, vocabulary, sentence structure, emotional expression, confidence level, and communication style.
Return a JSON response with the following structure:
{
  "big_five": {
    "openness": 0-100,
    "conscientiousness": 0-100,
    "extraversion": 0-100,
    "agreeableness": 0-100,
    "neuroticism": 0-100
  },
  "communication_style": {
    "formality": "formal|informal|neutral",
    "emotional_expression": "high|moderate|low",
    "assertiveness": "high|moderate|low",
    "complexity": "simple|moderate|complex"
  },
  "leadership_indicators": {
    "score": 0-100,
    "strengths": ["strength1", "strength2"],
    "areas_for_improvement": ["area1", "area2"]
  },
  "confidence_metrics": {
    "overall_confidence": 0-100,
    "self_assurance": 0-100,
    "certainty_level": 0-100
  },
  "emotional_intelligence": {
    "score": 0-100,
    "empathy": 0-100,
    "self_awareness": 0-100
  },
  "key_insights": ["insight1", "insight2", "insight3"],
  "summary": "A brief summary of the personality profile"
}
''';

  static const String _communicationCoachPrompt = '''
You are an expert communication coach AI. Analyze the given text and provide personalized improvement suggestions.
Return a JSON response with the following structure:
{
  "overall_score": 0-100,
  "strengths": ["strength1", "strength2", "strength3"],
  "improvements": [
    {
      "area": "area name",
      "suggestion": "detailed suggestion",
      "priority": "high|medium|low"
    }
  ],
  "practice_exercises": [
    {
      "type": "exercise type",
      "description": "exercise description"
    }
  ],
  "weekly_goals": ["goal1", "goal2", "goal3"]
}
''';

  static const String _speechAnalysisPrompt = '''
You are an expert speech and voice analyst. Analyze the transcribed speech and provide insights.
Return a JSON response with the following structure:
{
  "speech_metrics": {
    "clarity_score": 0-100,
    "pacing": "fast|moderate|slow",
    "fluency": 0-100,
    "fillers_count": number,
    "pauses_appropriateness": "good|needs_work"
  },
  "verbal_waste_percentage": 0-100,
  "sentiment_analysis": {
    "overall": "positive|negative|neutral",
    "emotions": ["emotion1", "emotion2"]
  },
  "communication_effectiveness": 0-100,
  "suggestions": ["suggestion1", "suggestion2"]
}
''';

  static const String _sentimentAnalysisPrompt = '''
You are a professional sentiment analysis engine.
Analyze the emotional tone of the text.
Return ONLY valid JSON in this format:

{
  "sentiment": "Positive | Negative | Neutral",
  "confidence": 0.0 to 1.0,
  "emotion": "Joy | Sadness | Anger | Fear | Love | Neutral"
}

Be context-aware.
If the text expresses sadness, loneliness, distress, or vulnerability,
classify it as Negative.
''';

  // ============ API METHODS ============

  /// Analyzes personality using OpenAI GPT
  Future<PersonalityAnalysisResult> analyzePersonality(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/chat/completions');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');

      final body = jsonEncode({
        'model': _model,
        'messages': [
          {'role': 'system', 'content': _personalitySystemPrompt},
          {
            'role': 'user',
            'content': 'Analyze this text for personality insights:\n\n$text'
          }
        ],
        'temperature': 0.3,
        'max_tokens': 2000,
      });

      request.write(body);

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      if (response.statusCode >= 400) {
        throw ServerFailure(
          message: 'OpenAI API error: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }

      final data = jsonDecode(responseBody);
      final content = data['choices'][0]['message']['content'];

      // Parse the JSON response from GPT
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
      if (jsonMatch == null) {
        throw UnexpectedFailure(message: 'Invalid response format from OpenAI');
      }

      final resultJson = jsonDecode(jsonMatch.group(0)!);
      return PersonalityAnalysisResult.fromJson(resultJson);
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } catch (e) {
      if (e is ServerFailure || e is NetworkFailure) rethrow;
      throw UnexpectedFailure(message: 'Personality analysis failed: $e');
    }
  }

  /// Gets personalized communication coaching
  Future<CommunicationCoachResult> getCommunicationCoaching(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/chat/completions');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');

      final body = jsonEncode({
        'model': _model,
        'messages': [
          {'role': 'system', 'content': _communicationCoachPrompt},
          {
            'role': 'user',
            'content': 'Analyze this text and provide coaching:\n\n$text'
          }
        ],
        'temperature': 0.5,
        'max_tokens': 1500,
      });

      request.write(body);

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      final data = jsonDecode(responseBody);
      final content = data['choices'][0]['message']['content'];

      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
      if (jsonMatch == null) {
        throw UnexpectedFailure(message: 'Invalid response format from OpenAI');
      }

      final resultJson = jsonDecode(jsonMatch.group(0)!);
      return CommunicationCoachResult.fromJson(resultJson);
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } catch (e) {
      if (e is ServerFailure || e is NetworkFailure) rethrow;
      throw UnexpectedFailure(message: 'Communication coaching failed: $e');
    }
  }

  /// Analyzes speech transcription
  Future<SpeechAnalysisResult> analyzeSpeech(String transcription) async {
    try {
      final uri = Uri.parse('$_baseUrl/chat/completions');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');

      final body = jsonEncode({
        'model': _model,
        'messages': [
          {'role': 'system', 'content': _speechAnalysisPrompt},
          {
            'role': 'user',
            'content': 'Analyze this speech transcription:\n\n$transcription'
          }
        ],
        'temperature': 0.3,
        'max_tokens': 1000,
      });

      request.write(body);

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      final data = jsonDecode(responseBody);
      final content = data['choices'][0]['message']['content'];

      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
      if (jsonMatch == null) {
        throw UnexpectedFailure(message: 'Invalid response format from OpenAI');
      }

      final resultJson = jsonDecode(jsonMatch.group(0)!);
      return SpeechAnalysisResult.fromJson(resultJson);
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } catch (e) {
      if (e is ServerFailure || e is NetworkFailure) rethrow;
      throw UnexpectedFailure(message: 'Speech analysis failed: $e');
    }
  }

  /// Generates AI-powered follow-up questions
  Future<List<String>> generateFollowUpQuestions(
    String text,
    String context,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/chat/completions');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');

      final body = jsonEncode({
        'model': _model,
        'messages': [
          {
            'role': 'system',
            'content':
                'Generate 5 thoughtful follow-up questions to help someone reflect on their communication. Return as a JSON array of strings.'
          },
          {
            'role': 'user',
            'content':
                'Based on this analysis context: "$context"\n\nAnd this text: "$text"\n\nGenerate follow-up questions.'
          }
        ],
        'temperature': 0.7,
        'max_tokens': 500,
      });

      request.write(body);

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      final data = jsonDecode(responseBody);
      final content = data['choices'][0]['message']['content'];

      // Parse the JSON array response
      final questions = List<String>.from(jsonDecode(content));
      return questions;
    } catch (e) {
      throw UnexpectedFailure(message: 'Follow-up generation failed: $e');
    }
  }

  /// Compares personality profiles over time
  Future<ComparisonResult> compareProfiles(
    String currentText,
    String previousText,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/chat/completions');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');

      final body = jsonEncode({
        'model': _model,
        'messages': [
          {
            'role': 'system',
            'content':
                'Compare two personality analyses and identify changes over time. Return JSON with improvement areas and regression risks.'
          },
          {
            'role': 'user',
            'content':
                'Current text: "$currentText"\n\nPrevious text: "$previousText"\n\nCompare and identify changes.'
          }
        ],
        'temperature': 0.3,
        'max_tokens': 1000,
      });

      request.write(body);

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      final data = jsonDecode(responseBody);
      final content = data['choices'][0]['message']['content'];

      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
      if (jsonMatch == null) {
        throw UnexpectedFailure(message: 'Invalid response format from OpenAI');
      }

      final resultJson = jsonDecode(jsonMatch.group(0)!);
      return ComparisonResult.fromJson(resultJson);
    } catch (e) {
      throw UnexpectedFailure(message: 'Profile comparison failed: $e');
    }
  }

  /// Analyzes sentiment of the text using OpenAI GPT
  Future<SentimentAnalysisResult> analyzeSentiment(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/chat/completions');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');

      final body = jsonEncode({
        'model': _model,
        'messages': [
          {'role': 'system', 'content': _sentimentAnalysisPrompt},
          {'role': 'user', 'content': 'Text: $text'}
        ],
        'temperature': 0.3,
        'max_tokens': 500,
      });

      request.write(body);

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      if (response.statusCode >= 400) {
        throw ServerFailure(
          message: 'OpenAI API error: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }

      final data = jsonDecode(responseBody);
      final content = data['choices'][0]['message']['content'];

      // Parse the JSON response from GPT
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
      if (jsonMatch == null) {
        throw UnexpectedFailure(message: 'Invalid response format from OpenAI');
      }

      final resultJson = jsonDecode(jsonMatch.group(0)!);
      return SentimentAnalysisResult.fromJson(resultJson);
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } catch (e) {
      if (e is ServerFailure || e is NetworkFailure) rethrow;
      throw UnexpectedFailure(message: 'Sentiment analysis failed: $e');
    }
  }
}

// ============ RESPONSE CLASSES ============

class PersonalityAnalysisResult {
  final BigFiveScores bigFive;
  final CommunicationStyle communicationStyle;
  final LeadershipIndicators leadershipIndicators;
  final ConfidenceMetrics confidenceMetrics;
  final EmotionalIntelligence emotionalIntelligence;
  final List<String> keyInsights;
  final String summary;

  PersonalityAnalysisResult({
    required this.bigFive,
    required this.communicationStyle,
    required this.leadershipIndicators,
    required this.confidenceMetrics,
    required this.emotionalIntelligence,
    required this.keyInsights,
    required this.summary,
  });

  factory PersonalityAnalysisResult.fromJson(Map<String, dynamic> json) {
    return PersonalityAnalysisResult(
      bigFive: BigFiveScores.fromJson(json['big_five'] ?? {}),
      communicationStyle:
          CommunicationStyle.fromJson(json['communication_style'] ?? {}),
      leadershipIndicators:
          LeadershipIndicators.fromJson(json['leadership_indicators'] ?? {}),
      confidenceMetrics:
          ConfidenceMetrics.fromJson(json['confidence_metrics'] ?? {}),
      emotionalIntelligence:
          EmotionalIntelligence.fromJson(json['emotional_intelligence'] ?? {}),
      keyInsights: List<String>.from(json['key_insights'] ?? []),
      summary: json['summary'] ?? '',
    );
  }
}

class BigFiveScores {
  final int openness;
  final int conscientiousness;
  final int extraversion;
  final int agreeableness;
  final int neuroticism;

  BigFiveScores({
    required this.openness,
    required this.conscientiousness,
    required this.extraversion,
    required this.agreeableness,
    required this.neuroticism,
  });

  factory BigFiveScores.fromJson(Map<String, dynamic> json) {
    return BigFiveScores(
      openness: json['openness'] ?? 50,
      conscientiousness: json['conscientiousness'] ?? 50,
      extraversion: json['extraversion'] ?? 50,
      agreeableness: json['agreeableness'] ?? 50,
      neuroticism: json['neuroticism'] ?? 50,
    );
  }
}

class CommunicationStyle {
  final String formality;
  final String emotionalExpression;
  final String assertiveness;
  final String complexity;

  CommunicationStyle({
    required this.formality,
    required this.emotionalExpression,
    required this.assertiveness,
    required this.complexity,
  });

  factory CommunicationStyle.fromJson(Map<String, dynamic> json) {
    return CommunicationStyle(
      formality: json['formality'] ?? 'neutral',
      emotionalExpression: json['emotional_expression'] ?? 'moderate',
      assertiveness: json['assertiveness'] ?? 'moderate',
      complexity: json['complexity'] ?? 'moderate',
    );
  }
}

class LeadershipIndicators {
  final int score;
  final List<String> strengths;
  final List<String> areasForImprovement;

  LeadershipIndicators({
    required this.score,
    required this.strengths,
    required this.areasForImprovement,
  });

  factory LeadershipIndicators.fromJson(Map<String, dynamic> json) {
    return LeadershipIndicators(
      score: json['score'] ?? 50,
      strengths: List<String>.from(json['strengths'] ?? []),
      areasForImprovement:
          List<String>.from(json['areas_for_improvement'] ?? []),
    );
  }
}

class ConfidenceMetrics {
  final int overallConfidence;
  final int selfAssurance;
  final int certaintyLevel;

  ConfidenceMetrics({
    required this.overallConfidence,
    required this.selfAssurance,
    required this.certaintyLevel,
  });

  factory ConfidenceMetrics.fromJson(Map<String, dynamic> json) {
    return ConfidenceMetrics(
      overallConfidence: json['overall_confidence'] ?? 50,
      selfAssurance: json['self_assurance'] ?? 50,
      certaintyLevel: json['certainty_level'] ?? 50,
    );
  }
}

class EmotionalIntelligence {
  final int score;
  final int empathy;
  final int selfAwareness;

  EmotionalIntelligence({
    required this.score,
    required this.empathy,
    required this.selfAwareness,
  });

  factory EmotionalIntelligence.fromJson(Map<String, dynamic> json) {
    return EmotionalIntelligence(
      score: json['score'] ?? 50,
      empathy: json['empathy'] ?? 50,
      selfAwareness: json['self_awareness'] ?? 50,
    );
  }
}

class CommunicationCoachResult {
  final int overallScore;
  final List<String> strengths;
  final List<ImprovementArea> improvements;
  final List<PracticeExercise> practiceExercises;
  final List<String> weeklyGoals;

  CommunicationCoachResult({
    required this.overallScore,
    required this.strengths,
    required this.improvements,
    required this.practiceExercises,
    required this.weeklyGoals,
  });

  factory CommunicationCoachResult.fromJson(Map<String, dynamic> json) {
    return CommunicationCoachResult(
      overallScore: json['overall_score'] ?? 0,
      strengths: List<String>.from(json['strengths'] ?? []),
      improvements: (json['improvements'] as List<dynamic>?)
              ?.map((e) => ImprovementArea.fromJson(e))
              .toList() ??
          [],
      practiceExercises: (json['practice_exercises'] as List<dynamic>?)
              ?.map((e) => PracticeExercise.fromJson(e))
              .toList() ??
          [],
      weeklyGoals: List<String>.from(json['weekly_goals'] ?? []),
    );
  }
}

class ImprovementArea {
  final String area;
  final String suggestion;
  final String priority;

  ImprovementArea({
    required this.area,
    required this.suggestion,
    required this.priority,
  });

  factory ImprovementArea.fromJson(Map<String, dynamic> json) {
    return ImprovementArea(
      area: json['area'] ?? '',
      suggestion: json['suggestion'] ?? '',
      priority: json['priority'] ?? 'medium',
    );
  }
}

class PracticeExercise {
  final String type;
  final String description;

  PracticeExercise({
    required this.type,
    required this.description,
  });

  factory PracticeExercise.fromJson(Map<String, dynamic> json) {
    return PracticeExercise(
      type: json['type'] ?? '',
      description: json['description'] ?? '',
    );
  }
}

class SpeechAnalysisResult {
  final SpeechMetrics speechMetrics;
  final int verbalWastePercentage;
  final SentimentAnalysis sentimentAnalysis;
  final int communicationEffectiveness;
  final List<String> suggestions;

  SpeechAnalysisResult({
    required this.speechMetrics,
    required this.verbalWastePercentage,
    required this.sentimentAnalysis,
    required this.communicationEffectiveness,
    required this.suggestions,
  });

  factory SpeechAnalysisResult.fromJson(Map<String, dynamic> json) {
    return SpeechAnalysisResult(
      speechMetrics: SpeechMetrics.fromJson(json['speech_metrics'] ?? {}),
      verbalWastePercentage: json['verbal_waste_percentage'] ?? 0,
      sentimentAnalysis:
          SentimentAnalysis.fromJson(json['sentiment_analysis'] ?? {}),
      communicationEffectiveness: json['communication_effectiveness'] ?? 0,
      suggestions: List<String>.from(json['suggestions'] ?? []),
    );
  }
}

class SpeechMetrics {
  final int clarityScore;
  final String pacing;
  final int fluency;
  final int fillersCount;
  final String pausesAppropriateness;

  SpeechMetrics({
    required this.clarityScore,
    required this.pacing,
    required this.fluency,
    required this.fillersCount,
    required this.pausesAppropriateness,
  });

  factory SpeechMetrics.fromJson(Map<String, dynamic> json) {
    return SpeechMetrics(
      clarityScore: json['clarity_score'] ?? 0,
      pacing: json['pacing'] ?? 'moderate',
      fluency: json['fluency'] ?? 0,
      fillersCount: json['fillers_count'] ?? 0,
      pausesAppropriateness: json['pauses_appropriateness'] ?? 'good',
    );
  }
}

class SentimentAnalysis {
  final String overall;
  final List<String> emotions;

  SentimentAnalysis({
    required this.overall,
    required this.emotions,
  });

  factory SentimentAnalysis.fromJson(Map<String, dynamic> json) {
    return SentimentAnalysis(
      overall: json['overall'] ?? 'neutral',
      emotions: List<String>.from(json['emotions'] ?? []),
    );
  }
}

class ComparisonResult {
  final List<String> improvements;
  final List<String> regressionRisks;
  final List<String> stableTraits;
  final String summary;

  ComparisonResult({
    required this.improvements,
    required this.regressionRisks,
    required this.stableTraits,
    required this.summary,
  });

  factory ComparisonResult.fromJson(Map<String, dynamic> json) {
    return ComparisonResult(
      improvements: List<String>.from(json['improvements'] ?? []),
      regressionRisks: List<String>.from(json['regression_risks'] ?? []),
      stableTraits: List<String>.from(json['stable_traits'] ?? []),
      summary: json['summary'] ?? '',
    );
  }
}

/// Sentiment Analysis Result - for text analysis
class SentimentAnalysisResult {
  final String sentiment;
  final double confidence;
  final String emotion;

  SentimentAnalysisResult({
    required this.sentiment,
    required this.confidence,
    required this.emotion,
  });

  factory SentimentAnalysisResult.fromJson(Map<String, dynamic> json) {
    return SentimentAnalysisResult(
      sentiment: json['sentiment']?.toString() ?? 'Neutral',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      emotion: json['emotion']?.toString() ?? 'Neutral',
    );
  }

  int get confidencePercentage => (confidence * 100).round();
}
