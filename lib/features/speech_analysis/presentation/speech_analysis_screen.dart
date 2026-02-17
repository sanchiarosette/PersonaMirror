import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../core/constants/app_constants.dart';

/// Speech Analysis Screen
/// Records voice and analyzes speech patterns
class SpeechAnalysisScreen extends StatefulWidget {
  const SpeechAnalysisScreen({super.key});

  @override
  State<SpeechAnalysisScreen> createState() => _SpeechAnalysisScreenState();
}

class _SpeechAnalysisScreenState extends State<SpeechAnalysisScreen> {
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  final TextEditingController _responseController = TextEditingController();

  bool _isListening = false;
  bool _speechAvailable = false;
  String _text = '';
  String _lastWords = '';
  double _confidence = 0.0;

  // Speech metrics
  int _wordCount = 0;
  int _fillerWordCount = 0;
  double _wordsPerMinute = 0;
  int _pauseCount = 0;

  // Analysis results
  Map<String, dynamic>? _analysisResult;

  final List<String> _samplePrompts = [
    'Tell me about yourself',
    'Describe your greatest strength',
    'Why should we hire you?',
    'Tell me about a challenging situation',
  ];

  String? _selectedPrompt;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  @override
  void dispose() {
    _responseController.dispose();
    super.dispose();
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speechToText.initialize();
    setState(() {});
  }

  void _startListening() async {
    if (!_speechAvailable) {
      _showMessage('Speech recognition not available');
      return;
    }

    await _speechToText.listen(
      onResult: (result) {
        setState(() {
          _text = result.recognizedWords;
          _confidence = result.confidence;
          _wordCount =
              _text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
          _detectFillerWords();
        });
      },
      listenMode: stt.ListenMode.dictation,
    );

    setState(() => _isListening = true);
  }

  void _stopListening() async {
    await _speechToText.stop();
    setState(() => _isListening = false);
    _calculateMetrics();
  }

  void _detectFillerWords() {
    final fillerWords = [
      'um',
      'uh',
      'like',
      'you know',
      'basically',
      'literally'
    ];
    final words = _text.toLowerCase().split(RegExp(r'\s+'));
    _fillerWordCount = words.where((w) => fillerWords.contains(w)).length;
  }

  void _calculateMetrics() {
    // Calculate words per minute based on recording duration
    // This is a simplified calculation
    _wordsPerMinute = _wordCount > 0 ? (_wordCount / 1.5) : 0;
    _pauseCount = _text.split('...').length - 1;
  }

  Future<void> _analyzeSpeech() async {
    if (_text.trim().length < 10) {
      _showMessage('Please speak more to analyze');
      return;
    }

    setState(() => _isListening = false);

    // Simulate analysis
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _analysisResult = {
        'overallScore': 72,
        'speakingPace': _wordsPerMinute.round(),
        'fillerWords': _fillerWordCount,
        'clarityScore': 75,
        'confidenceScore': 68,
        'paceScore': _wordsPerMinute > 120 && _wordsPerMinute < 160 ? 85 : 60,
        'transcript': _text,
        'strengths': [
          'Good vocal variety',
          'Clear pronunciation',
          'Confident tone detected',
        ],
        'improvements': [
          'Reduce filler words (um, uh, like)',
          'Work on speaking pace',
          'Add more pauses for emphasis',
        ],
      };
    });
  }

  void _clearResults() {
    setState(() {
      _text = '';
      _lastWords = '';
      _confidence = 0.0;
      _wordCount = 0;
      _fillerWordCount = 0;
      _wordsPerMinute = 0;
      _pauseCount = 0;
      _analysisResult = null;
      _selectedPrompt = null;
      _responseController.clear();
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Speech Analysis'),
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
          // Prompt suggestions
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.defaultPadding),
              itemCount: _samplePrompts.length,
              itemBuilder: (context, index) {
                final prompt = _samplePrompts[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(prompt),
                    selected: _selectedPrompt == prompt,
                    onSelected: (selected) {
                      setState(
                          () => _selectedPrompt = selected ? prompt : null);
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Recording section
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Selected prompt
                  if (_selectedPrompt != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Prompt: $_selectedPrompt',
                        style: TextStyle(
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Transcript display
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your Response',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: Text(
                              _text.isEmpty
                                  ? 'Tap the microphone to start recording...'
                                  : _text,
                              style: TextStyle(
                                color:
                                    _text.isEmpty ? Colors.grey.shade500 : null,
                              ),
                            ),
                          ),
                          if (_confidence > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                'Confidence: ${(_confidence * 100).toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Live metrics
                  if (_isListening || _wordCount > 0) _buildLiveMetrics(),
                  const SizedBox(height: 16),

                  // Control buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed:
                              _isListening ? _stopListening : _startListening,
                          icon: Icon(_isListening ? Icons.stop : Icons.mic),
                          label: Text(_isListening
                              ? 'Stop Recording'
                              : 'Start Recording'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                _isListening ? Colors.red.shade100 : null,
                            foregroundColor: _isListening ? Colors.red : null,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: (_text.isNotEmpty && !_isListening)
                              ? _analyzeSpeech
                              : null,
                          icon: const Icon(Icons.analytics),
                          label: const Text('Analyze'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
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

  Widget _buildLiveMetrics() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildMetricItem('Words', '$_wordCount'),
        _buildMetricItem('Filler', '$_fillerWordCount'),
        _buildMetricItem('WPM', '${_wordsPerMinute.round()}'),
      ],
    );
  }

  Widget _buildMetricItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Speech Analysis Results',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => setState(() => _analysisResult = null),
                  child: const Text('Dismiss'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Overall score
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
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Speech metrics
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildScoreItem('Clarity', result['clarityScore'] as int),
                _buildScoreItem('Confidence', result['confidenceScore'] as int),
                _buildScoreItem('Pace', result['paceScore'] as int),
              ],
            ),
            const SizedBox(height: 24),

            // Speaking stats
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  _buildStatRow(
                      'Speaking Pace', '${result['speakingPace']} WPM'),
                  _buildStatRow(
                      'Filler Words', '${result['fillerWords']} detected'),
                  _buildStatRow('Transcript Length', '${_wordCount} words'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Strengths
            if ((result['strengths'] as List).isNotEmpty) ...[
              const Text(
                'Strengths',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ...(result['strengths'] as List).map((s) => ListTile(
                    leading:
                        const Icon(Icons.check_circle, color: Colors.green),
                    title: Text(s as String),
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
              ...(result['improvements'] as List).map((s) => ListTile(
                    leading: const Icon(Icons.lightbulb, color: Colors.orange),
                    title: Text(s as String),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  )),
            ],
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

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }
}
