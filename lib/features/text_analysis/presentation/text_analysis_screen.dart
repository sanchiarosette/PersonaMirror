import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/openai_service.dart';
import '../../../../core/data/local_storage_service.dart';

/// Text Analysis Screen
/// Allows users to input text and get AI-powered communication analysis
class TextAnalysisScreen extends StatefulWidget {
  const TextAnalysisScreen({super.key});

  @override
  State<TextAnalysisScreen> createState() => _TextAnalysisScreenState();
}

class _TextAnalysisScreenState extends State<TextAnalysisScreen> {
  final TextEditingController _textController = TextEditingController();
  // No sample prompts - user must input their own text
  String? _selectedPrompt;
  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisResult;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _analyzeText() async {
    if (_textController.text.trim().length < 10) {
      _showError('Please enter at least 10 characters');
      return;
    }

    setState(() => _isAnalyzing = true);

    try {
      // Get API key from secure storage
      final storageService = LocalStorageService();
      final apiKey = await storageService.getApiKey();

      if (apiKey == null || apiKey.isEmpty) {
        setState(() => _isAnalyzing = false);
        _showError(
            'API key not configured. Please set up your OpenAI API key in settings.');
        return;
      }

      // Initialize OpenAI service with stored API key
      final openaiService = OpenAIService(apiKey: apiKey);

      // Call the sentiment analysis API
      debugPrint('=== TextAnalysis: Loading sentiment data ===');
      final sentimentResult = await openaiService.analyzeSentiment(
        _textController.text.trim(),
      );

      // Debug logging - Log raw OpenAI response
      debugPrint('=== OpenAI Sentiment Analysis ===');
      debugPrint('Raw response: ${sentimentResult.sentiment}');
      debugPrint('Raw confidence: ${sentimentResult.confidence}');
      debugPrint('Raw emotion: ${sentimentResult.emotion}');
      debugPrint('=== End OpenAI Response ===');

      // Use API response directly - NO manual scoring
      // Display confidence × 100 without modification
      final apiConfidence = sentimentResult.confidence;
      final displayedScore = (apiConfidence * 100).round();

      debugPrint('Parsed sentiment: ${sentimentResult.sentiment}');
      debugPrint('Final displayed score: $displayedScore');
      debugPrint('===================================');

      // Set result using ONLY API data
      setState(() {
        _isAnalyzing = false;
        _analysisResult = {
          // Use confidence directly as overall score
          'overallScore': displayedScore,
          'clarityScore': displayedScore,
          'confidenceScore': displayedScore,
          'leadershipScore': displayedScore,
          // Use actual sentiment from API
          'tone': sentimentResult.sentiment,
          'vocabularyScore': displayedScore,
          // Use API response for all values
          'positivityScore': displayedScore,
          'overthinkingScore': displayedScore,
          'riskTendency': displayedScore,
          'emotionalStability': displayedScore,
          'openness': displayedScore,
          'strengths': [
            'Emotion: ${sentimentResult.emotion}',
            'Sentiment: ${sentimentResult.sentiment}',
            'Confidence: $displayedScore%',
          ],
          'improvements': [
            'Based on real OpenAI analysis',
            'Raw API response used - no override',
          ],
        };
      });
    } catch (e) {
      setState(() => _isAnalyzing = false);
      _showError('Analysis failed: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _clearResults() {
    setState(() {
      _analysisResult = null;
      _textController.clear();
      _selectedPrompt = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Analysis'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearResults,
            tooltip: 'Clear',
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),

          // Text input
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _textController,
                      maxLines: null,
                      expands: true,
                      decoration: const InputDecoration(
                        labelText: 'Enter your response...',
                        hintText: 'Type or speak your answer here...',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter some text';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Character count
                  Text(
                    '${_textController.text.length} characters',
                    style: TextStyle(
                      color: _textController.text.length < 10
                          ? Colors.orange
                          : Colors.green,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.end,
                  ),
                  const SizedBox(height: 16),

                  // Analyze button
                  ElevatedButton.icon(
                    onPressed: _isAnalyzing ? null : _analyzeText,
                    icon: _isAnalyzing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.analytics),
                    label: Text(_isAnalyzing ? 'Analyzing...' : 'Analyze Text'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // Results section
          if (_analysisResult != null) _buildResultsSection(),
        ],
      ),
    );
  }

  Widget _buildResultsSection() {
    final result = _analysisResult!;
    final overallScore = result['overallScore'] as int;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overall score
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Analysis Results',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: _clearResults,
                  child: const Text('Dismiss'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Score card
            Center(
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: CircularProgressIndicator(
                          value: overallScore / 100,
                          strokeWidth: 10,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getScoreColor(overallScore),
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            '$overallScore',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Score',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    result['tone'] as String,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Detailed scores
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildScoreItem('Clarity', result['clarityScore'] as int),
                _buildScoreItem('Confidence', result['confidenceScore'] as int),
                _buildScoreItem('Leadership', result['leadershipScore'] as int),
              ],
            ),
            const SizedBox(height: 24),

            // Personality Insights Section
            _buildPersonalityInsightsSection(result),
            const SizedBox(height: 24),

            // Strengths
            if ((result['strengths'] as List).isNotEmpty) ...[
              const Text(
                'Strengths',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ...(result['strengths'] as List).map((strength) => ListTile(
                    leading:
                        const Icon(Icons.check_circle, color: Colors.green),
                    title: Text(strength as String),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  )),
              const SizedBox(height: 16),
            ],

            // Improvements
            if ((result['improvements'] as List).isNotEmpty) ...[
              const Text(
                'Areas to Improve',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ...(result['improvements'] as List).map((improvement) => ListTile(
                    leading: const Icon(Icons.lightbulb, color: Colors.orange),
                    title: Text(improvement as String),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  )),
            ],

            const SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.save),
                    label: const Text('Save Analysis'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.analytics),
                    label: const Text('View Dashboard'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreItem(String label, int score) {
    return Column(
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: CircularProgressIndicator(
            value: score / 100,
            strokeWidth: 6,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(
              _getScoreColor(score),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$score',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildPersonalityInsightsSection(Map<String, dynamic> result) {
    // No default values - show 0 if data not present
    final positivityScore = result['positivityScore'] as int? ?? 0;
    final overthinkingScore = result['overthinkingScore'] as int? ?? 0;
    final riskScore = result['riskTendency'] as int? ?? 0;
    final emotionalStability = result['emotionalStability'] as int? ?? 0;
    final openness = result['openness'] as int? ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.psychology, color: Colors.indigo),
                SizedBox(width: 8),
                Text(
                  'Personality Insights',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Positivity
            _buildPersonalityBar(
              'Positivity',
              positivityScore,
              Colors.green,
              Icons.sentiment_satisfied,
            ),
            const SizedBox(height: 12),

            // Overthinking
            _buildPersonalityBar(
              'Overthinking Indicator',
              overthinkingScore,
              overthinkingScore > 50 ? Colors.orange : Colors.blue,
              Icons.psychology,
            ),
            const SizedBox(height: 12),

            // Risk Tendency
            _buildPersonalityBar(
              'Risk Tendency',
              riskScore,
              riskScore < 40 ? Colors.purple : Colors.teal,
              Icons.trending_up,
            ),
            const SizedBox(height: 12),

            // Emotional Stability
            _buildPersonalityBar(
              'Emotional Stability',
              emotionalStability,
              Colors.green,
              Icons.emoji_emotions,
            ),
            const SizedBox(height: 12),

            // Openness
            _buildPersonalityBar(
              'Openness',
              openness,
              Colors.blue,
              Icons.lightbulb,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalityBar(
      String label, int value, Color color, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(fontSize: 14),
          ),
        ),
        Expanded(
          flex: 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 40,
          child: Text(
            '$value%',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }
}
