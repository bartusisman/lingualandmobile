import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:lingualandfrontend/components/voice_recognition_component.dart';
import 'package:lingualandfrontend/services/vocabulary_service.dart';
import '../hangman_game/hangman_words.dart' as fallback_words;

class VoiceGame extends StatefulWidget {
  const VoiceGame({Key? key}) : super(key: key);

  @override
  State<VoiceGame> createState() => _VoiceGameState();
}

class _VoiceGameState extends State<VoiceGame> {
  final VocabularyService _vocabularyService = VocabularyService();
  Future<List<String>>? _wordsFuture;
  bool _permissionsGranted = false;
  bool _gameStarted = false;
  int _currentWordIndex = 0;
  int _score = 0;
  bool _gameCompleted = false;
  List<String> _wordList = [];

  @override
  void initState() {
    super.initState();
    _wordsFuture = _fetchWords();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final microphoneStatus = await Permission.microphone.status;
    final speechStatus = await Permission.speech.status;

    setState(() {
      _permissionsGranted =
          microphoneStatus.isGranted && speechStatus.isGranted;
    });

    if (!_permissionsGranted) {
      _requestPermissions();
    }
  }

  Future<void> _requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.microphone,
      Permission.speech,
    ].request();

    setState(() {
      _permissionsGranted = statuses[Permission.microphone]!.isGranted &&
          statuses[Permission.speech]!.isGranted;
    });
  }

  Future<List<String>> _fetchWords() async {
    List<String> words =
        await _vocabularyService.getWordsForCurrentUserModule();
    if (words.isEmpty) {
      print("Voice Game: No words from service, using fallback.");
      words = fallback_words.getWordList();
      if (words.isEmpty) {
        throw Exception("Failed to load any words for the game.");
      }
    }
    return words;
  }

  void _startGame(List<String> words) {
    setState(() {
      _gameStarted = true;
      _wordList = words;
      _currentWordIndex = 0;
      _score = 0;
      _gameCompleted = false;
    });
  }

  void _handlePronunciationResult(bool isCorrect) {
    if (isCorrect) {
      setState(() {
        _score += 10;
        if (_currentWordIndex < _wordList.length - 1) {
          _currentWordIndex++;
        } else {
          _gameCompleted = true;
        }
      });
    }
  }

  void _resetGame() {
    setState(() {
      _currentWordIndex = 0;
      _score = 0;
      _gameCompleted = false;
    });
  }

  void _exitGame() {
    setState(() {
      _gameStarted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_gameStarted) {
      return _buildOnboardingScreen();
    }

    if (_gameCompleted) {
      return _buildGameCompletedScreen();
    }

    return _buildGameScreen();
  }

  Widget _buildOnboardingScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Pronunciation Game'),
        backgroundColor: Colors.purple,
        centerTitle: true,
      ),
      body: FutureBuilder<List<String>>(
        future: _wordsFuture,
        builder: (context, snapshot) {
          // Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Error State
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'Error loading words: ${snapshot.error}\nPlease try again later.',
                  style: const TextStyle(color: Colors.red, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          // No Data State
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('No words found for this module.',
                  style: TextStyle(fontSize: 18)),
            );
          }

          // Data Loaded State
          final words = snapshot.data!;
          final theme = Theme.of(context);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Pronunciation Practice',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  'Improve your pronunciation skills by saying each word correctly!',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 30),
                Card(
                  elevation: 3,
                  color: Colors.purple.shade50,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Game Rules:',
                          style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.purple.shade700),
                        ),
                        const SizedBox(height: 10),
                        _buildRulePoint('Words will be shown one by one.'),
                        _buildRulePoint(
                            'Tap the microphone button and pronounce the word.'),
                        _buildRulePoint(
                            'If correct, you move to the next word and earn points.'),
                        _buildRulePoint(
                            'Complete all words (${words.length}) to win!'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'Your words for this round:',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.purple.shade100),
                  ),
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    alignment: WrapAlignment.center,
                    children: words
                        .map((word) => Chip(
                              label: Text(word),
                              backgroundColor: Colors.purple.shade100,
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  icon: const Icon(Icons.play_arrow, size: 24),
                  label: const Text('Start Game'),
                  onPressed: () {
                    _startGame(words);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 15),
                    textStyle: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (!_permissionsGranted)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Microphone permission required',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _requestPermissions,
                          child: const Text('Grant Permissions'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGameScreen() {
    if (_wordList.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Voice Game')),
        body: const Center(child: Text("Error: No words available")),
      );
    }

    // Get current word
    String currentWord = _wordList[_currentWordIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Pronunciation Game'),
        backgroundColor: Colors.purple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _exitGame,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetGame,
            tooltip: 'Reset Game',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Progress tracker
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Word ${_currentWordIndex + 1}/${_wordList.length}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Score: $_score',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              // Progress indicator
              LinearProgressIndicator(
                value: _wordList.isEmpty
                    ? 0
                    : _currentWordIndex / _wordList.length,
                backgroundColor: Colors.grey[200],
                color: Colors.purple,
                minHeight: 8,
              ),

              // Game area
              Expanded(
                child: Center(
                  child: VoiceRecognitionComponent(
                    targetWord: currentWord,
                    onPronunciationResult: _handlePronunciationResult,
                    inactiveColor: Colors.purple,
                  ),
                ),
              ),

              // Word list
              Container(
                height: 100,
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _wordList.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8.0),
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: index == _currentWordIndex
                            ? Colors.purple
                            : index < _currentWordIndex
                                ? Colors.green
                                : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _wordList[index],
                        style: TextStyle(
                          color: index == _currentWordIndex ||
                                  index < _currentWordIndex
                              ? Colors.white
                              : Colors.black,
                          fontWeight: index == _currentWordIndex
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 16,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameCompletedScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Completed'),
        backgroundColor: Colors.purple,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.celebration,
              size: 100,
              color: Colors.amber,
            ),
            const SizedBox(height: 24),
            const Text(
              'Congratulations!',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'You completed all ${_wordList.length} words',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Final Score: $_score',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _resetGame,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Play Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _exitGame,
                  icon: const Icon(Icons.home),
                  label: const Text('Main Menu'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[300],
                    foregroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget for rule points
  Widget _buildRulePoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple)),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontSize: 16, height: 1.3))),
        ],
      ),
    );
  }
}
