import 'package:flutter/material.dart';
import '../../../../services/vocabulary_service.dart';
import 'hangman_game_screen.dart';
import 'grid_background_painter.dart'; // Reuse the grid painter
import 'hangman_words.dart' as fallback_words; // Fallback words

class HangmanWordPreviewScreen extends StatefulWidget {
  const HangmanWordPreviewScreen({super.key});

  @override
  State<HangmanWordPreviewScreen> createState() =>
      _HangmanWordPreviewScreenState();
}

class _HangmanWordPreviewScreenState extends State<HangmanWordPreviewScreen> {
  final VocabularyService _vocabularyService = VocabularyService();
  Future<List<String>>? _wordsFuture;
  Map<String, String> _wordImageMap = {};

  @override
  void initState() {
    super.initState();
    // Fetch words when the screen initializes
    _wordsFuture = _fetchWords();
  }

  Future<List<String>> _fetchWords() async {
    List<String> words =
        await _vocabularyService.getWordsForCurrentUserModule();

    // Get the image map from VocabularyService
    _wordImageMap = _vocabularyService.getWordImageMap();

    if (words.isEmpty) {
      print("Preview Screen: No words from service, using fallback.");
      // Use fallback if service fails or returns empty
      words = fallback_words.getWordList();
      // Ensure the fallback words have some default image mapping
      if (words.isNotEmpty && _wordImageMap.isEmpty) {
        // Create empty image mappings to prevent null errors
        for (var word in words) {
          _wordImageMap[word] = '';
        }
      }

      if (words.isEmpty) {
        // If even fallback is empty, throw error to show in FutureBuilder
        throw Exception("Failed to load any words for the game.");
      }
    }
    return words;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Get Ready!'),
        backgroundColor: Colors.lightBlue,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: CustomPaint(
              painter: GridBackgroundPainter(),
            ),
          ),
          // Content based on Future state
          FutureBuilder<List<String>>(
            future: _wordsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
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
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                // This case should ideally be handled by the error/fallback in _fetchWords
                return const Center(
                  child: Text(
                    'No words found for this module.',
                    style: TextStyle(fontSize: 18),
                  ),
                );
              } else {
                // Words loaded successfully
                final words = snapshot.data!;
                return _buildWordList(context, words);
              }
            },
          ),
        ],
      ),
    );
  }

  // Widget to display the word list and start button
  Widget _buildWordList(BuildContext context, List<String> words) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Here are your words for this Hangman challenge:",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.deepPurple,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 15),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blueGrey.shade200)),
              child: ListView.builder(
                itemCount: words.length,
                itemBuilder: (context, index) {
                  final word = words[index];
                  final imageUrl = _wordImageMap[word];

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.lightBlue.shade100,
                      child: Text('${index + 1}',
                          style: const TextStyle(color: Colors.black54)),
                    ),
                    title: Text(word,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w400)),
                    trailing: imageUrl != null && imageUrl.isNotEmpty
                        ? Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: NetworkImage(imageUrl),
                                fit: BoxFit.cover,
                              ),
                            ),
                          )
                        : null,
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start Game!'),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 15),
                textStyle: const TextStyle(fontSize: 18)),
            onPressed: () {
              // Navigate to HangmanGameScreen, passing the fetched words and image map
              Navigator.pushReplacement(
                // Use replacement so back button doesn't return here
                context,
                MaterialPageRoute(
                  builder: (context) => HangmanGameScreen(
                    wordList: words,
                    wordImageMap: _wordImageMap,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
