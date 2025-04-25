import 'package:flutter/material.dart';
import './flappy_pronounciation_game.dart';
import '../../../../services/vocabulary_service.dart'; // Import service
import '../hangman_game/hangman_words.dart'
    as fallback_words; // Import fallback
import './grid_background_painter.dart'; // Import painter
import 'package:permission_handler/permission_handler.dart';

class FlappyGameOnboardScreen extends StatefulWidget {
  // No longer needs wordList in constructor
  const FlappyGameOnboardScreen({Key? key}) : super(key: key);

  @override
  State<FlappyGameOnboardScreen> createState() =>
      _FlappyGameOnboardScreenState();
}

class _FlappyGameOnboardScreenState extends State<FlappyGameOnboardScreen> {
  final VocabularyService _vocabularyService = VocabularyService();
  Future<List<String>>? _wordsFuture;
  bool _permissionsGranted = false;

  @override
  void initState() {
    super.initState();
    _wordsFuture = _fetchWords(); // Fetch words on init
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
      print("Onboard Screen: No words from service, using fallback.");
      words = fallback_words.getWordList();
      if (words.isEmpty) {
        throw Exception("Failed to load any words for the game.");
      }
    }
    return words;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('How to Play: Flappy Word'),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
      ),
      body: Stack(
        // Use Stack for background
        children: [
          Positioned.fill(
            child: CustomPaint(painter: GridBackgroundPainter()), // Background
          ),
          FutureBuilder<List<String>>(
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
              // No Data / Empty List State (should be caught by error/fallback in _fetchWords ideally)
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Text('No words found for this module.',
                      style: TextStyle(fontSize: 18)),
                );
              }

              // --- Data Loaded State ---
              final words = snapshot.data!;
              final theme = Theme.of(context);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ... (Title, Description - same as before) ...
                    Text(
                      'Pronunciation Flappy Bird',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      'Help the bird fly through the gates by pronouncing the words correctly!',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: Colors.black54),
                    ),
                    const SizedBox(height: 30),

                    // ... (Rules Card - same as before, using `words.length`) ...
                    Card(
                      elevation: 3,
                      color: Colors.deepPurple.shade50.withOpacity(0.9),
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
                                  color: Colors.deepPurple.shade700),
                            ),
                            const SizedBox(height: 10),
                            _buildRulePoint('The bird flies towards gates.'),
                            _buildRulePoint(
                                'The word to pronounce appears at the top.'),
                            _buildRulePoint(
                                'Tap the microphone button to make the bird pass.'),
                            _buildRulePoint(
                                'Pass through all gates (${words.length}) to win!'), // Use fetched words length
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // ... (Display Words - same as before, using `words`) ...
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
                        color: Colors.white
                            .withOpacity(0.85), // Make slightly opaque
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.deepPurple.shade100),
                      ),
                      child: Wrap(
                        spacing: 8.0,
                        runSpacing: 4.0,
                        alignment: WrapAlignment.center,
                        children: words
                            .map((word) => Chip(
                                  label: Text(word),
                                  backgroundColor: Colors.deepPurple.shade100,
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // ... (Start Button - same as before, passing `words`) ...
                    ElevatedButton.icon(
                      icon: const Icon(Icons.flight_takeoff, size: 24),
                      label: const Text('Start Game'),
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => FlappyPronunciationGame(
                                wordList: words), // Pass fetched words
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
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
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Helper widget for rule points (Keep this)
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
                  color: Colors.deepPurple)),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontSize: 16, height: 1.3))),
        ],
      ),
    );
  }
}
