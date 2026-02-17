import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../constants/app_constants.dart';
import '../error/failures.dart';
import '../../features/text_analysis/domain/entities/text_analysis.dart';

/// API Service for NLP Analysis
/// Handles all communication with the NLP backend
/// Using standard HttpClient for broader compatibility
class NlpApiService {
  final String _baseUrl;
  final String _apiKey;

  NlpApiService({String? baseUrl, String? apiKey})
      : _baseUrl = baseUrl ?? AppConstants.baseUrl,
        _apiKey = apiKey ?? '';

  /// Analyzes text and returns comprehensive NLP metrics
  Future<TextAnalysisResult> analyzeText(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze/text');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(jsonEncode({'text': text}));

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode >= 400) {
        throw ServerFailure(
          message: 'API error: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }

      client.close();
      return _parseTextAnalysisResponse(jsonDecode(responseBody), text);
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } on HttpException catch (e) {
      throw ServerFailure(message: 'HTTP error: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure(message: 'Text analysis failed: $e');
    }
  }

  /// Analyzes text with tone detection focus
  Future<ToneAnalysisResponse> analyzeTone(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze/tone');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(jsonEncode({'text': text}));

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      client.close();
      return ToneAnalysisResponse.fromJson(jsonDecode(responseBody));
    } catch (e) {
      throw UnexpectedFailure(message: 'Tone analysis failed: $e');
    }
  }

  /// Analyzes clarity and readability
  Future<ClarityAnalysisResponse> analyzeClarity(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze/clarity');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(jsonEncode({'text': text}));

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      client.close();
      return ClarityAnalysisResponse.fromJson(jsonDecode(responseBody));
    } catch (e) {
      throw UnexpectedFailure(message: 'Clarity analysis failed: $e');
    }
  }

  /// Generates improvement suggestions
  Future<List<String>> generateSuggestions(String text, String analysis) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze/suggestions');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(jsonEncode({'text': text, 'analysis': analysis}));

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      final List<dynamic> data = jsonDecode(responseBody)['suggestions'];
      return data.map((e) => e.toString()).toList();
    } catch (e) {
      throw UnexpectedFailure(message: 'Suggestion generation failed: $e');
    }
  }

  /// Generates follow-up questions based on analysis
  Future<List<FollowUpQuestion>> generateFollowUps(
    String text,
    String prompt,
    AnalysisType type,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/generate/follow-ups');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(
        jsonEncode({'text': text, 'prompt': prompt, 'type': type.name}),
      );

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      final List<dynamic> data = jsonDecode(responseBody)['questions'];
      return data.map((e) => FollowUpQuestion.fromJson(e)).toList();
    } catch (e) {
      throw UnexpectedFailure(message: 'Follow-up generation failed: $e');
    }
  }

  // ============ ADDITIONAL NLP FEATURES ============

  /// Extracts keywords from text using NLP
  Future<KeywordExtractionResult> extractKeywords(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze/keywords');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(jsonEncode({'text': text, 'max_keywords': 20}));

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      return KeywordExtractionResult.fromJson(jsonDecode(responseBody));
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure(message: 'Keyword extraction failed: $e');
    }
  }

  /// Generates text summary using NLP
  Future<SummarizationResult> summarizeText(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze/summarize');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(jsonEncode(
          {'text': text, 'max_sentences': 3, 'summary_type': 'extract'}));

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      return SummarizationResult.fromJson(jsonDecode(responseBody));
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure(message: 'Text summarization failed: $e');
    }
  }

  /// Named Entity Recognition - detects people, places, organizations
  Future<NerResult> analyzeEntities(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze/entities');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(jsonEncode({'text': text}));

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      return NerResult.fromJson(jsonDecode(responseBody));
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure(message: 'Entity recognition failed: $e');
    }
  }

  /// Detects language and returns language code
  Future<LanguageDetectionResult> detectLanguage(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze/language');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(jsonEncode({'text': text}));

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      return LanguageDetectionResult.fromJson(jsonDecode(responseBody));
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure(message: 'Language detection failed: $e');
    }
  }

  /// Analyzes emotions in text (joy, anger, sadness, etc.)
  Future<EmotionAnalysisResult> analyzeEmotions(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze/emotions');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(jsonEncode({'text': text}));

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      return EmotionAnalysisResult.fromJson(jsonDecode(responseBody));
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure(message: 'Emotion analysis failed: $e');
    }
  }

  /// Calculates readability scores (Flesch, Gunning Fog, etc.)
  Future<ReadabilityResult> analyzeReadability(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze/readability');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(jsonEncode({'text': text}));

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      return ReadabilityResult.fromJson(jsonDecode(responseBody));
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure(message: 'Readability analysis failed: $e');
    }
  }

  /// Analyzes word frequency and patterns
  Future<WordFrequencyResult> analyzeWordFrequency(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze/word-frequency');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(
          jsonEncode({'text': text, 'top_n': 20, 'exclude_stop_words': true}));

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      return WordFrequencyResult.fromJson(jsonDecode(responseBody));
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure(message: 'Word frequency analysis failed: $e');
    }
  }

  /// Analyzes sentence structure and complexity
  Future<SentenceAnalysisResult> analyzeSentenceStructure(String text) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze/sentences');
      final client = HttpClient();

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.write(jsonEncode({'text': text}));

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      client.close();

      return SentenceAnalysisResult.fromJson(jsonDecode(responseBody));
    } on SocketException catch (e) {
      throw NetworkFailure(message: 'Network error: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure(message: 'Sentence analysis failed: $e');
    }
  }

  /// Parses the API response into TextAnalysisResult
  TextAnalysisResult _parseTextAnalysisResponse(
    Map<String, dynamic> data,
    String originalText,
  ) {
    return TextAnalysisResult(
      id: data['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      text: originalText,
      analyzedAt:
          DateTime.tryParse(data['analyzed_at'] ?? '') ?? DateTime.now(),
      tone: Tone.fromString(data['tone'] ?? 'neutral'),
      clarityScore: (data['clarity_score'] ?? 0.0).toDouble(),
      confidenceScore: (data['confidence_score'] ?? 0.0).toDouble(),
      leadershipScore: (data['leadership_score'] ?? 0.0).toDouble(),
      vocabularyRichness: (data['vocabulary_richness'] ?? 0.0).toDouble(),
      grammarAnalysis: _parseGrammarAnalysis(data['grammar_analysis'] ?? {}),
      personalityInsights:
          _parsePersonalityInsights(data['personality_insights'] ?? {}),
      strengths: _parseList(data['strengths']),
      improvements: _parseList(data['improvements']),
      sentimentSegments: _parseSentimentSegments(
        data['sentiment_segments'] ?? [],
      ),
    );
  }

  /// Parses personality insights from API response
  PersonalityInsights _parsePersonalityInsights(Map<String, dynamic> data) {
    return PersonalityInsights.fromMap(data);
  }

  GrammarAnalysis _parseGrammarAnalysis(Map<String, dynamic> data) {
    return GrammarAnalysis(
      score: (data['score'] ?? 0.0).toDouble(),
      errorCount: data['error_count'] ?? 0,
      issues: (data['issues'] ?? [])
          .map<GrammarIssue>(
            (e) => GrammarIssue(
              type: e['type'] ?? 'unknown',
              description: e['description'] ?? '',
              startIndex: e['start_index'] ?? 0,
              endIndex: e['end_index'] ?? 0,
              suggestion: e['suggestion'] ?? '',
            ),
          )
          .toList(),
    );
  }

  List<SentimentSegment> _parseSentimentSegments(List<dynamic> data) {
    return data
        .map<SentimentSegment>(
          (e) => SentimentSegment(
            text: e['text'] ?? '',
            sentimentScore: (e['sentiment_score'] ?? 0.0).toDouble(),
            tone: Tone.fromString(e['tone'] ?? 'neutral'),
          ),
        )
        .toList();
  }

  List<String> _parseList(dynamic data) {
    if (data == null) return [];
    if (data is List) return data.map((e) => e.toString()).toList();
    return [data.toString()];
  }
}

/// Response classes for API
class ToneAnalysisResponse {
  final Tone tone;
  final double score;
  final Map<String, double> emotions;

  ToneAnalysisResponse({
    required this.tone,
    required this.score,
    required this.emotions,
  });

  factory ToneAnalysisResponse.fromJson(Map<String, dynamic> json) {
    return ToneAnalysisResponse(
      tone: Tone.fromString(json['tone'] ?? 'neutral'),
      score: (json['score'] ?? 0.0).toDouble(),
      emotions: Map<String, double>.from(json['emotions'] ?? {}),
    );
  }
}

class ClarityAnalysisResponse {
  final double score;
  final double readabilityIndex;
  final List<String> suggestions;

  ClarityAnalysisResponse({
    required this.score,
    required this.readabilityIndex,
    required this.suggestions,
  });

  factory ClarityAnalysisResponse.fromJson(Map<String, dynamic> json) {
    return ClarityAnalysisResponse(
      score: (json['score'] ?? 0.0).toDouble(),
      readabilityIndex: (json['readability_index'] ?? 0.0).toDouble(),
      suggestions: List<String>.from(json['suggestions'] ?? []),
    );
  }
}

/// Analysis type enumeration
enum AnalysisType { text, speech, combined }

/// Follow-up question from API
class FollowUpQuestion {
  final String question;
  final String category;
  final String difficulty;

  const FollowUpQuestion({
    required this.question,
    required this.category,
    required this.difficulty,
  });

  factory FollowUpQuestion.fromJson(Map<String, dynamic> json) {
    return FollowUpQuestion(
      question: json['question'] ?? '',
      category: json['category'] ?? 'general',
      difficulty: json['difficulty'] ?? 'medium',
    );
  }
}

// ============ NEW NLP RESPONSE CLASSES ============

/// Keyword extraction result
class KeywordExtractionResult {
  final List<Keyword> keywords;
  final Map<String, double> topicScores;

  KeywordExtractionResult({
    required this.keywords,
    required this.topicScores,
  });

  factory KeywordExtractionResult.fromJson(Map<String, dynamic> json) {
    return KeywordExtractionResult(
      keywords: (json['keywords'] as List<dynamic>?)
              ?.map((e) => Keyword.fromJson(e))
              .toList() ??
          [],
      topicScores: Map<String, double>.from(json['topic_scores'] ?? {}),
    );
  }
}

class Keyword {
  final String text;
  final double score;
  final String? category;

  Keyword({
    required this.text,
    required this.score,
    this.category,
  });

  factory Keyword.fromJson(Map<String, dynamic> json) {
    return Keyword(
      text: json['text'] ?? '',
      score: (json['score'] ?? 0.0).toDouble(),
      category: json['category'],
    );
  }
}

/// Text summarization result
class SummarizationResult {
  final String summary;
  final List<String> keyPoints;
  final int originalLength;
  final int summaryLength;
  final double compressionRatio;

  SummarizationResult({
    required this.summary,
    required this.keyPoints,
    required this.originalLength,
    required this.summaryLength,
    required this.compressionRatio,
  });

  factory SummarizationResult.fromJson(Map<String, dynamic> json) {
    return SummarizationResult(
      summary: json['summary'] ?? '',
      keyPoints: List<String>.from(json['key_points'] ?? []),
      originalLength: json['original_length'] ?? 0,
      summaryLength: json['summary_length'] ?? 0,
      compressionRatio: (json['compression_ratio'] ?? 0.0).toDouble(),
    );
  }
}

/// Named Entity Recognition result
class NerResult {
  final List<NamedEntity> entities;
  final Map<String, int> entityCounts;

  NerResult({
    required this.entities,
    required this.entityCounts,
  });

  factory NerResult.fromJson(Map<String, dynamic> json) {
    return NerResult(
      entities: (json['entities'] as List<dynamic>?)
              ?.map((e) => NamedEntity.fromJson(e))
              .toList() ??
          [],
      entityCounts: Map<String, int>.from(json['entity_counts'] ?? {}),
    );
  }
}

class NamedEntity {
  final String text;
  final String type; // PERSON, ORG, GPE, DATE, etc.
  final int startIndex;
  final int endIndex;
  final double confidence;

  NamedEntity({
    required this.text,
    required this.type,
    required this.startIndex,
    required this.endIndex,
    required this.confidence,
  });

  factory NamedEntity.fromJson(Map<String, dynamic> json) {
    return NamedEntity(
      text: json['text'] ?? '',
      type: json['type'] ?? 'UNKNOWN',
      startIndex: json['start_index'] ?? 0,
      endIndex: json['end_index'] ?? 0,
      confidence: (json['confidence'] ?? 0.0).toDouble(),
    );
  }
}

/// Language detection result
class LanguageDetectionResult {
  final String languageCode;
  final String languageName;
  final double confidence;
  final List<LanguageProbability> alternatives;

  LanguageDetectionResult({
    required this.languageCode,
    required this.languageName,
    required this.confidence,
    required this.alternatives,
  });

  factory LanguageDetectionResult.fromJson(Map<String, dynamic> json) {
    return LanguageDetectionResult(
      languageCode: json['language_code'] ?? 'en',
      languageName: json['language_name'] ?? 'English',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      alternatives: (json['alternatives'] as List<dynamic>?)
              ?.map((e) => LanguageProbability.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class LanguageProbability {
  final String languageCode;
  final String languageName;
  final double probability;

  LanguageProbability({
    required this.languageCode,
    required this.languageName,
    required this.probability,
  });

  factory LanguageProbability.fromJson(Map<String, dynamic> json) {
    return LanguageProbability(
      languageCode: json['language_code'] ?? '',
      languageName: json['language_name'] ?? '',
      probability: (json['probability'] ?? 0.0).toDouble(),
    );
  }
}

/// Emotion analysis result
class EmotionAnalysisResult {
  final Map<String, double> emotions;
  final String dominantEmotion;
  final double dominantScore;
  final List<EmotionSegment> segments;

  EmotionAnalysisResult({
    required this.emotions,
    required this.dominantEmotion,
    required this.dominantScore,
    required this.segments,
  });

  factory EmotionAnalysisResult.fromJson(Map<String, dynamic> json) {
    return EmotionAnalysisResult(
      emotions: Map<String, double>.from(json['emotions'] ?? {}),
      dominantEmotion: json['dominant_emotion'] ?? 'neutral',
      dominantScore: (json['dominant_score'] ?? 0.0).toDouble(),
      segments: (json['segments'] as List<dynamic>?)
              ?.map((e) => EmotionSegment.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class EmotionSegment {
  final String text;
  final String emotion;
  final double score;

  EmotionSegment({
    required this.text,
    required this.emotion,
    required this.score,
  });

  factory EmotionSegment.fromJson(Map<String, dynamic> json) {
    return EmotionSegment(
      text: json['text'] ?? '',
      emotion: json['emotion'] ?? 'neutral',
      score: (json['score'] ?? 0.0).toDouble(),
    );
  }
}

/// Readability analysis result
class ReadabilityResult {
  final double fleschReadingEase;
  final double fleschKincaidGrade;
  final double gunningFogIndex;
  final String gradeLevel;
  final String interpretation;

  ReadabilityResult({
    required this.fleschReadingEase,
    required this.fleschKincaidGrade,
    required this.gunningFogIndex,
    required this.gradeLevel,
    required this.interpretation,
  });

  factory ReadabilityResult.fromJson(Map<String, dynamic> json) {
    return ReadabilityResult(
      fleschReadingEase: (json['flesch_reading_ease'] ?? 0.0).toDouble(),
      fleschKincaidGrade: (json['flesch_kincaid_grade'] ?? 0.0).toDouble(),
      gunningFogIndex: (json['gunning_fog_index'] ?? 0.0).toDouble(),
      gradeLevel: json['grade_level'] ?? 'Unknown',
      interpretation: json['interpretation'] ?? 'Unknown',
    );
  }
}

/// Word frequency analysis result
class WordFrequencyResult {
  final List<WordFrequency> topWords;
  final int totalWords;
  final int uniqueWords;
  final double typeTokenRatio;
  final Map<String, int> ngrams;

  WordFrequencyResult({
    required this.topWords,
    required this.totalWords,
    required this.uniqueWords,
    required this.typeTokenRatio,
    required this.ngrams,
  });

  factory WordFrequencyResult.fromJson(Map<String, dynamic> json) {
    return WordFrequencyResult(
      topWords: (json['top_words'] as List<dynamic>?)
              ?.map((e) => WordFrequency.fromJson(e))
              .toList() ??
          [],
      totalWords: json['total_words'] ?? 0,
      uniqueWords: json['unique_words'] ?? 0,
      typeTokenRatio: (json['type_token_ratio'] ?? 0.0).toDouble(),
      ngrams: Map<String, int>.from(json['ngrams'] ?? {}),
    );
  }
}

class WordFrequency {
  final String word;
  final int count;
  final double frequency;

  WordFrequency({
    required this.word,
    required this.count,
    required this.frequency,
  });

  factory WordFrequency.fromJson(Map<String, dynamic> json) {
    return WordFrequency(
      word: json['word'] ?? '',
      count: json['count'] ?? 0,
      frequency: (json['frequency'] ?? 0.0).toDouble(),
    );
  }
}

/// Sentence structure analysis result
class SentenceAnalysisResult {
  final int totalSentences;
  final double averageSentenceLength;
  final List<SentenceInfo> sentences;
  final Map<String, dynamic> complexityMetrics;

  SentenceAnalysisResult({
    required this.totalSentences,
    required this.averageSentenceLength,
    required this.sentences,
    required this.complexityMetrics,
  });

  factory SentenceAnalysisResult.fromJson(Map<String, dynamic> json) {
    return SentenceAnalysisResult(
      totalSentences: json['total_sentences'] ?? 0,
      averageSentenceLength:
          (json['average_sentence_length'] ?? 0.0).toDouble(),
      sentences: (json['sentences'] as List<dynamic>?)
              ?.map((e) => SentenceInfo.fromJson(e))
              .toList() ??
          [],
      complexityMetrics:
          Map<String, dynamic>.from(json['complexity_metrics'] ?? {}),
    );
  }
}

class SentenceInfo {
  final String text;
  final int wordCount;
  final double complexityScore;
  final String complexityLevel;

  SentenceInfo({
    required this.text,
    required this.wordCount,
    required this.complexityScore,
    required this.complexityLevel,
  });

  factory SentenceInfo.fromJson(Map<String, dynamic> json) {
    return SentenceInfo(
      text: json['text'] ?? '',
      wordCount: json['word_count'] ?? 0,
      complexityScore: (json['complexity_score'] ?? 0.0).toDouble(),
      complexityLevel: json['complexity_level'] ?? 'medium',
    );
  }
}
